#!/usr/bin/env bash
# Test of scripts/helpers/game.sh.

# shellcheck source=../lib.sh
source "$(dirname "$(realpath "$0")")/../lib.sh"

test_exe_found_in_command() {
  command='"/steam/proton" run "/games/Some Game/Game.EXE" -windowed "/games/Some Game/B.exe"'
  resolve_game_executable >/dev/null
  check_equals "executable" "/games/Some Game/Game.EXE" "$GAME_EXECUTABLE"
  check_equals "directory and name" "/games/Some Game Game.EXE" "$GAME_DIRECTORY $GAME_FILENAME"
}

test_launch_kind() {
  command='"/games/Game.exe"'
  resolve_game_executable >/dev/null
  check_equals "a .exe in a prefix" 0 "$SCB_GAME_NATIVE"

  WINEPREFIX=""
  resolve_game_executable >/dev/null
  check_equals "a .exe without a prefix" 1 "$SCB_GAME_NATIVE"

  WINEPREFIX=/prefix
  command='"/games/game.sh"'
  resolve_game_executable >/dev/null
  check_equals "no .exe" 1 "$SCB_GAME_NATIVE"
}

test_config_paths() {
  GAMES_PATH=$SANDBOX/games
  mkdir -p "$GAMES_PATH/steam" "$GAMES_PATH/lutris"
  echo 'LOADED+=" steam"' >"$GAMES_PATH/steam/1234.conf"
  echo 'LOADED+=" lutris"' >"$GAMES_PATH/lutris/some-game.local.env"

  SCB_APPID=1234
  load_game_configs >/dev/null
  SCB_APPID=lutris/some-game
  load_game_configs >/dev/null
  check_equals "a numeric id and a provider id" " steam lutris" "$LOADED"
}

test_executable_swap_and_restore() {
  local dir

  check_status "restore before any swap" 1 restore_game_executable

  command='"/games/Game.exe"'
  resolve_game_executable >/dev/null
  replace_game_executable /games/rungame.bat >/dev/null
  restore_game_executable >/dev/null
  check_equals "restored" '"/games/Game.exe"' "$command"

  for dir in "/games/C&C" "/games/Some Game" "/games/Game [GOTY]"; do
    command="\"$dir/Game.exe\" -windowed"
    resolve_game_executable >/dev/null
    replace_game_executable "$dir/rungame.bat" >/dev/null
    check_equals "swapped in $dir" "\"$dir/rungame.bat\" -windowed" "$command"
  done
}

test_symlink_directory() {
  mkdir -p "$SANDBOX/target/old" "$SANDBOX/saves"
  echo save >"$SANDBOX/saves/a.sav"

  symlink_directory "$SANDBOX/missing" "$SANDBOX/target" >/dev/null
  check_status "a missing source leaves the target" 0 test -d "$SANDBOX/target/old"

  symlink_directory "$SANDBOX/saves" "$SANDBOX/target"
  symlink_directory "$SANDBOX/saves" "$SANDBOX/target"
  check_equals "target linked twice" "$SANDBOX/saves save" \
    "$(readlink "$SANDBOX/target") $(cat "$SANDBOX/saves/a.sav")"

  symlink_directory "$SANDBOX/saves" "$SANDBOX/new/parent/target"
  check_equals "target under missing parents" "$SANDBOX/saves" \
    "$(readlink "$SANDBOX/new/parent/target")"

  echo blocker >"$SANDBOX/file"
  check_status "an unlinkable target" 0 symlink_directory "$SANDBOX/saves" "$SANDBOX/file/target"
}

# A path under a regular file stands for a folder the launch cannot write.
test_game_file_edits() {
  echo old >"$SANDBOX/a.txt"
  echo blocker >"$SANDBOX/file"

  write_game_file "$SANDBOX/a.txt" '[Settings]' 'Key = 1'
  check_equals "written" "[Settings]|Key = 1" "$(paste -sd '|' "$SANDBOX/a.txt")"
  check_status "an unwritable file" 0 write_game_file "$SANDBOX/file/a.txt" line

  echo old >"$SANDBOX/b.txt"
  remove_game_files "$SANDBOX/a.txt" "$SANDBOX/missing.txt" "$SANDBOX/b.txt"
  check_equals "removed" "" "$(find "$SANDBOX" -name '[ab].txt')"
  mkdir -p "$SANDBOX/dir/sub"
  check_status "an unremovable file" 0 remove_game_files "$SANDBOX/dir"
  check_status "a folder kept" 0 test -d "$SANDBOX/dir/sub"
}

# A launch's LD_LIBRARY_PATH must not reach curl: a broken libcurl there would stop it.
test_download_game_file() {
  local file="$SANDBOX/new dir/file.dll"

  mkdir -p "$SANDBOX/broken-lib"
  : >"$SANDBOX/broken-lib/libcurl.so.4"
  echo first >"$SANDBOX/source.dll"
  LD_LIBRARY_PATH=$SANDBOX/broken-lib download_game_file "$file" "file://$SANDBOX/source.dll" \
    >/dev/null 2>&1
  check_equals "downloaded" first "$(cat "$file")"

  echo second >"$SANDBOX/source.dll"
  echo edited >"$file"
  download_game_file "$file" "file://$SANDBOX/source.dll" >/dev/null 2>&1
  check_equals "a present file kept" edited "$(cat "$file")"

  check_status "a failing URL" 0 download_game_file "$SANDBOX/other.dll" "file://$SANDBOX/missing"
  check_status "no file from it" 1 test -e "$SANDBOX/other.dll"

  echo blocker >"$SANDBOX/file"
  check_status "an unwritable folder" 0 download_game_file "$SANDBOX/file/a.dll" \
    "file://$SANDBOX/source.dll"
}

test_download_cache() {
  echo cached >"$SANDBOX/source.dll"
  download_game_file "$SANDBOX/a.dll" "file://$SANDBOX/source.dll" >/dev/null 2>&1
  check_equals "the download kept in the cache" cached \
    "$(cat "$(cache_file "file://$SANDBOX/source.dll")")"
  check_status "copied, not linked to the cache" 1 test -L "$SANDBOX/a.dll"

  rm "$SANDBOX/source.dll"
  download_game_file "$SANDBOX/b.dll" "file://$SANDBOX/source.dll" >/dev/null 2>&1
  check_equals "an unreachable URL served from the cache" cached "$(cat "$SANDBOX/b.dll")"

  download_game_file "$SANDBOX/d.dll" "file://$SANDBOX/missing" "file://$SANDBOX/source.dll" \
    >/dev/null 2>&1
  check_equals "a failing URL falls back to the next" cached "$(cat "$SANDBOX/d.dll")"

  echo other >"$SANDBOX/other.dll"
  download_game_file "$SANDBOX/e.dll" "file://$SANDBOX/source.dll" "file://$SANDBOX/other.dll" \
    >/dev/null 2>&1
  check_equals "the first working URL wins" cached "$(cat "$SANDBOX/e.dll")"

  echo whole >"$SANDBOX/new.dll"
  echo partial >"$(cache_file "file://$SANDBOX/new.dll").part"
  download_game_file "$SANDBOX/c.dll" "file://$SANDBOX/new.dll" >/dev/null 2>&1
  check_equals "a leftover .part ignored" whole "$(cat "$SANDBOX/c.dll")"
  check_equals "no partial file left" "" "$(find "$DOWNLOAD_CACHE_PATH" "$SANDBOX" -name '*.part')"
}

# An archive already in place is the download: the test needs no network.
test_download_game_archive_file() {
  mkdir -p "$SANDBOX/release" "$SANDBOX/game"
  echo mod >"$SANDBOX/release/mod.asi"
  7z a "$SANDBOX/game/mod.dll.download" "$SANDBOX/release/mod.asi" >/dev/null

  download_game_archive_file "$SANDBOX/game/mod.dll" mod.asi "file://$SANDBOX/missing" \
    >/dev/null 2>&1
  check_equals "member extracted as the file" mod "$(cat "$SANDBOX/game/mod.dll")"
  check_status "archive removed" 1 test -e "$SANDBOX/game/mod.dll.download"

  7z a "$SANDBOX/game/other.dll.download" "$SANDBOX/release/mod.asi" >/dev/null
  download_game_archive_file "$SANDBOX/game/other.dll" missing.asi "file://$SANDBOX/missing" \
    >/dev/null 2>&1
  check_status "a missing member leaves no file" 1 test -e "$SANDBOX/game/other.dll"
  check_status "nor a partial one" 1 test -e "$SANDBOX/game/other.dll.part"

  echo kept >"$SANDBOX/game/kept.dll"
  7z a "$SANDBOX/game/kept.dll.download" "$SANDBOX/release/mod.asi" >/dev/null
  download_game_archive_file "$SANDBOX/game/kept.dll" mod.asi "file://$SANDBOX/missing" \
    >/dev/null 2>&1
  check_equals "a present file kept" kept "$(cat "$SANDBOX/game/kept.dll")"
}

test_rungame_bat() {
  GAME_DIRECTORY=$SANDBOX/game
  GAME_EXECUTABLE=$GAME_DIRECTORY/Game.exe
  __game_appid=4321
  command="\"$GAME_EXECUTABLE\""
  mkdir -p "$GAME_DIRECTORY"

  launch_via_rungame_bat >/dev/null
  check_equals "rungame.bat" 'set SteamAppId=4321|set SteamGameId=4321|"Game.exe"' \
    "$(paste -sd '|' "$GAME_DIRECTORY/rungame.bat")"
  check_equals "command" "\"$GAME_DIRECTORY/rungame.bat\"" "$command"

  echo edited >"$GAME_DIRECTORY/rungame.bat"
  launch_via_rungame_bat >/dev/null
  check_equals "an existing rungame.bat kept" edited "$(cat "$GAME_DIRECTORY/rungame.bat")"
}

test_d3d8to9_from_cache() {
  echo d3d8 >"$SANDBOX/dll"
  seed_download \
    "https://github.com/crosire/d3d8to9/releases/download/v${D3D8TO9_VERSION}/d3d8.dll" \
    "$SANDBOX/dll"

  install_d3d8to9 "$SANDBOX/game" >/dev/null
  check_equals "d3d8.dll" d3d8 "$(cat "$SANDBOX/game/d3d8.dll")"
}

# An installer in the cache is the download: the test needs no network.
test_physx_order() {
  local installer="$WINEPREFIX/PhysX-9.13.0604-SystemSoftware-Legacy.msi"
  local url=https://us.download.nvidia.com/Windows/9.13.0604/${installer##*/}

  : >"$SANDBOX/msi"
  seed_download "$url" "$SANDBOX/msi"
  install_physx_legacy >/dev/null
  check_equals "winetricks, then msiexec" "winetricks [-q] [--force] [physx]|wine [msiexec] [/i] \
[$installer] [/qn]" "$(paste -sd '|' "$STUB_LOG")"

  rm -f "$WINEPREFIX"/.physx* "$installer"
  : >"$STUB_LOG"
  rm "$(cache_file "$url")"
  mkdir "$(cache_file "$url")"
  install_physx_legacy >/dev/null 2>&1
  check_equals "no installer, no msiexec" "winetricks [-q] [--force] [physx]" \
    "$(paste -sd '|' "$STUB_LOG")"

  rm -f "$WINEPREFIX"/.physx*
  fake_command "$SANDBOX/failing" 1
  COMPAT_WINETRICKS_BINARY=$SANDBOX/failing check_status "a failing winetricks" 1 \
    install_physx_legacy
}

run_tests
