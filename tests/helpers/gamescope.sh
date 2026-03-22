#!/usr/bin/env bash
# Test of scripts/helpers/gamescope.sh.

# shellcheck source=../lib.sh
source "$(dirname "$(realpath "$0")")/../lib.sh"

mode_state() {
  echo "${SCB_NOSCOPE-} ${MANGOHUD-} ${PROTON_ENABLE_WAYLAND--} [${SCB_GAMESCOPE_ARGS-}]"
}

test_mode_switch() {
  enable_proton_wayland
  enable_gamescope >/dev/null
  check_equals "enable_gamescope" "0 0 0 [--mangoapp -f]" "$(mode_state)"

  disable_gamescope >/dev/null
  check_equals "disable_gamescope" "1 1 1 []" "$(mode_state)"
}

test_wayland_off_stays_off() {
  disable_proton_wayland
  enable_gamescope >/dev/null
  disable_gamescope >/dev/null
  check_equals "Wayland off before gamescope" "1 1 0 []" "$(mode_state)"

  enable_proton_wayland
  enable_gamescope >/dev/null
  disable_proton_wayland
  disable_gamescope >/dev/null
  check_equals "Wayland off inside gamescope" "1 1 0 []" "$(mode_state)"
}

test_game_mode_clears_proton_values() {
  SCB_GAMEMODE=1
  export PROTON_FRAME_RATE=30 PROTON_ENABLE_WAYLAND=1
  enable_gamescope >/dev/null
  check_equals "Game Mode" "1 1 0 []" "$(mode_state)"
  check_unset PROTON_FRAME_RATE
}

test_missing_gamescope_keeps_it_off() {
  GAMESCOPE_BIN=$SANDBOX/missing
  enable_proton_wayland
  enable_gamescope >/dev/null
  check_equals "without gamescope" "1 1 1 []" "$(mode_state)"
}

test_framerate_limit() {
  set_framerate_limit 90 >/dev/null
  enable_gamescope >/dev/null
  check_equals "limit in gamescope" "[--mangoapp -f -r 90]" "[$SCB_GAMESCOPE_ARGS]"
  check_unset PROTON_FRAME_RATE

  disable_gamescope >/dev/null
  check_equals "limit without gamescope" "[] 90" "[$SCB_GAMESCOPE_ARGS] $PROTON_FRAME_RATE"

  set_framerate_limit >/dev/null
  check_equals "default limit" 60 "$PROTON_FRAME_RATE"
}

test_flags_added_once() {
  add_gamescope_flag "-b" " -w 1920 " "-b" >/dev/null
  check_equals "added" "-b -w 1920" "$SCB_GAMESCOPE_ARGS"

  remove_gamescope_flag "-b" >/dev/null
  check_equals "removed" "-w 1920" "$SCB_GAMESCOPE_ARGS"
}

run_tests
