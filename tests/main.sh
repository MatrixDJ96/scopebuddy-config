#!/usr/bin/env bash
# Test of scripts/main.sh: profiles, layers, entry points and every tracked game config.
# shellcheck disable=SC2016  # fixture layers are shell code written to files

# shellcheck source=lib.sh
source "$(dirname "$(realpath "$0")")/lib.sh"

test_layer_order() {
  local layer

  GAMES_PATH=$SANDBOX/games
  mkdir -p "$GAMES_PATH/lutris"

  for layer in env local.env conf local.conf; do
    echo "LAYERS+=\" $layer\"" >"$GAMES_PATH/lutris/g.$layer"
  done

  SCB_APPID=lutris/g
  load_game_configs >/dev/null
  check_equals "layers" " env local.env conf local.conf" "$LAYERS"
}

auto_display_after_configs() {
  GAMES_PATH=$SANDBOX/games
  mkdir -p "$GAMES_PATH/lutris"
  echo "$1" >"$GAMES_PATH/lutris/g.conf"

  enable_auto_res
  enable_auto_vrr
  enable_auto_refresh
  enable_auto_frame_limit
  enable_auto_hdr
  SCB_APPID=lutris/g
  load_game_configs >/dev/null
  echo "$SCB_AUTO_RES $SCB_AUTO_VRR $SCB_AUTO_REFRESH $SCB_AUTO_FRAME_LIMIT $SCB_AUTO_HDR"
}

test_auto_display_needs_gamescope() {
  check_equals "gamescope off" "0 0 0 0 1" "$(auto_display_after_configs disable_gamescope)"
  check_equals "gamescope on" "1 1 1 1 1" "$(auto_display_after_configs enable_gamescope)"
}

run_tests
