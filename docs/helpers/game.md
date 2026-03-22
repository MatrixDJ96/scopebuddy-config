# Game helpers

The `helpers/game.sh` helpers: the game executable, game files and the components they
download.

## How it works

### The executable

`resolve_game_executable` parses `${command}` for the first absolute `/…/*.exe` path (any case)
and sets `GAME_FILENAME`, `GAME_DIRECTORY`, `GAME_EXECUTABLE`, and `SCB_GAME_NATIVE`
([launch kind](../architecture/loading-order.md#launch-kind)).

`replace_game_executable` without an argument leaves an empty `""` word in `${command}` where
the executable was, and `restore_game_executable` then returns 0 but leaves that word, so pass
the new path. `restore_game_executable` returns status 1, silent, when no swap came first.

`launch_via_rungame_bat` generates `rungame.bat` setting `SteamAppId`/`SteamGameId` to
`SCB_APPID` as the launcher detected it or the environment set it (the Steam id on Steam,
`<provider>/<id>` elsewhere; kept once written). It writes it beside `GAME_EXECUTABLE`, or
beside `<exe>` in `GAME_DIRECTORY`, a relative `<directory>` under it or an absolute one, and
swaps `${command}` to launch through it.

### Files

A missing `symlink_directory` source is skipped with a warning
([a save folder is not linked](../pitfalls.md#a-save-folder-is-not-linked)), and a link that
cannot be made logs a warning too: the game then starts on its Linux saves alone.

`remove_game_files` and `write_game_file` log a warning and return 0 when the file cannot be
removed or written (a read-only folder, or a missing one for `write_game_file`, which does not
create it): a step a game can do without never stops the launch. A game config editing a file
another way (`sed -i`, `mkdir -p`) wraps it in `if ! …; then scb_log_warning …; fi` for the
same reason.

`download_game_file` fills the file, unless it exists, from the cache `DOWNLOAD_CACHE_PATH`
(`~/.cache/scopebuddy/downloads/` unless `XDG_CACHE_HOME` is set), trying each URL: a URL
already cached is copied with no network, a new one is first downloaded there with curl,
`LD_PRELOAD` and `LD_LIBRARY_PATH` removed. A cached file is named after its URL with every
character outside `A-Z a-z 0-9 . _ -` turned into `_`, so a new release is a new file. Nothing
cleans the cache: delete a file to fetch it again, or the folder to empty it. curl writes into
`<cache file>.part` and the copy into `<file>.part`, each renamed when complete, so an
interrupted launch leaves no truncated file behind to be reused. A failed copy counts as a
failed URL. When every URL fails, or the folders cannot be created, it logs an error and
returns 0.

`download_game_archive_file` downloads an archive through `download_game_file` unless the file
exists, extracts one member with `7z`, which the host needs, into `<file>.part` renamed to the
file when complete, and deletes the archive, which sits as `<file>.download` until then; a bad
archive in the cache fails every launch until its cache file is deleted; a failed download or a
missing member logs an error, leaves no file and returns 0.

### Installers

`install_d3d8to9` returns 0 when the download fails, as `download_game_file`, and keeps an
existing `d3d8.dll`; the game also needs `WINEDLLOVERRIDES="d3d8.dll=n,b"`.

`install_ultimate_asi_loader` downloads the 64-bit Ultimate ASI Loader release
`ULTIMATE_ASI_LOADER_VERSION` (MIT, <https://github.com/ThirteenAG/Ultimate-ASI-Loader>)
through `download_game_archive_file`, its `dinput8.dll` under the name given (`winmm.dll`,
`version.dll`, …), and keeps an existing one; the game also needs
`WINEDLLOVERRIDES="<name>=n,b"`. A new `D3D8TO9_VERSION` or `ULTIMATE_ASI_LOADER_VERSION`
reaches a game dir only once its DLL is deleted.

`install_physx_legacy` installs once (flag files `.physx` and `.physx_legacy`) the runtime that
`download_game_file` keeps in the prefix as `PhysX-9.13.0604-SystemSoftware-Legacy.msi`, from
NVIDIA's download server, fetched again whenever it is missing from the prefix, flag files or
not; a failed download skips the install until a later launch, and a failed install aborts the
launch.

`install_pspcsdk_emulator_v11` downloads the PsPcSdkEmulator `v1.1` `version.dll` (PSN login
emulator for Sony PC ports, MPL-2.0, <https://github.com/LNDF/PsPcSdkEmulator>) into the game
dir through `download_game_file`, so a `version.dll` already there stays; the game also needs
`WINEDLLOVERRIDES="version.dll=n,b"`.

## Reference

### Executable helpers

| Function                  | Purpose                                                           |
| ------------------------- | ----------------------------------------------------------------- |
| `resolve_game_executable` | Set `GAME_*` and `SCB_GAME_NATIVE` from `${command}`              |
| `replace_game_executable` | Swap `GAME_EXECUTABLE` for a new path inside `${command}`         |
| `restore_game_executable` | Revert to the executable captured on the first swap               |
| `launch_via_rungame_bat`  | `[<exe> [<directory>]]`: launch through a generated `rungame.bat` |

### File helpers

| Function                     | Purpose                                                                                                                                                                          |
| ---------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `symlink_directory`          | `<source> <target>`: replace the target dir with a symlink to a source dir ([a symlinked directory loses its contents](../pitfalls.md#a-symlinked-directory-loses-its-contents)) |
| `remove_game_files`          | `<file>...`: delete the files, a failure only a warning                                                                                                                          |
| `write_game_file`            | `<file> <line>...`: write the lines as the file, replacing it, a failure only a warning                                                                                          |
| `download_game_file`         | `<file> <url>...`: download unless the file exists                                                                                                                               |
| `download_game_archive_file` | `<file> <member> <url>...`: download an archive and extract one member as the file, unless the file exists                                                                       |

### Installer helpers

| Function                       | Purpose                                                                                                 |
| ------------------------------ | ------------------------------------------------------------------------------------------------------- |
| `install_d3d8to9`              | `<directory>`: download the d3d8to9 release `d3d8.dll` (`D3D8TO9_VERSION`) into a target dir            |
| `install_physx_legacy`         | Install the NVIDIA PhysX legacy runtime into the prefix, once                                           |
| `install_pspcsdk_emulator_v11` | Download the PsPcSdkEmulator `version.dll` into the game dir                                            |
| `install_ultimate_asi_loader`  | `<directory> <dll name>`: download Ultimate ASI Loader (`ULTIMATE_ASI_LOADER_VERSION`) under a DLL name |
