#!/usr/bin/env bash
# Test of scripts/helpers/proton.sh.

# shellcheck source=../lib.sh
source "$(dirname "$(realpath "$0")")/../lib.sh"

SR=DXVK_NVAPI_DRS_NGX_DLSS_SR_OVERRIDE_RENDER_PRESET_SELECTION
RR=DXVK_NVAPI_DRS_NGX_DLSS_RR_OVERRIDE_RENDER_PRESET_SELECTION

# dlss_case <upgrade> <sr preset> <rr preset> [<argument>...]: "-" stands for a preset left unset.
dlss_case() {
  check_equals "enable_proton_dlss_upgrade ${*:4}" "$1 $2 $3" "$(
    enable_proton_dlss_upgrade "${@:4}" >/dev/null
    echo "$PROTON_DLSS_UPGRADE ${!SR--} ${!RR--}"
  )"
}

test_dlss_upgrade() {
  dlss_case 1 - -
  dlss_case 0 - - 0
  dlss_case 1 - - 1
  dlss_case 0 render_preset_k render_preset_latest k
  dlss_case 0 render_preset_k render_preset_j k j
  dlss_case 1 render_preset_k render_preset_latest latest k
  dlss_case 310 render_preset_k render_preset_latest 310 k
  dlss_case 1 render_preset_k render_preset_j Latest K J

  enable_proton_dlss_upgrade k j >/dev/null
  disable_proton_dlss_upgrade
  check_equals "disable_proton_dlss_upgrade" "0 - -" "$PROTON_DLSS_UPGRADE ${!SR--} ${!RR--}"
}

test_upgrade_versions() {
  enable_proton_xess_upgrade
  check_equals "no version" 1 "$PROTON_XESS_UPGRADE"

  enable_proton_fsr4_upgrade latest
  check_equals "latest" 1 "$PROTON_FSR4_UPGRADE"

  enable_proton_fsr4_upgrade
  check_equals "fsr4 no version" 1 "$PROTON_FSR4_UPGRADE"

  enable_proton_xess_upgrade 2.1.0
  check_equals "a version" 2.1.0 "$PROTON_XESS_UPGRADE"

  enable_proton_fsr4_upgrade 4.0.2
  check_equals "fsr4 version" 4.0.2 "$PROTON_FSR4_UPGRADE"
}

test_vkd3d_heap_token() {
  export VKD3D_CONFIG=dxr
  enable_proton_vkd3d_heap
  enable_proton_vkd3d_heap
  check_equals "token added once" dxr,descriptor_heap "$VKD3D_CONFIG"

  disable_proton_vkd3d_heap
  disable_proton_vkd3d_heap
  check_equals "opt-out added once" dxr,no_descriptor_heap "$VKD3D_CONFIG"

  enable_proton_vkd3d_heap
  check_equals "opt-out removed" dxr,descriptor_heap "$VKD3D_CONFIG"

  export VKD3D_CONFIG=dxr,descriptor_heap,pipeline_library
  disable_proton_vkd3d_heap
  check_equals "other tokens kept" dxr,pipeline_library,no_descriptor_heap "$VKD3D_CONFIG"
  check_equals "IFS kept" $' \t\n' "$IFS"

  unset VKD3D_CONFIG
  enable_proton_vkd3d_heap
  check_equals "token alone" descriptor_heap "$VKD3D_CONFIG"
  disable_proton_vkd3d_heap
  check_equals "opt-out alone" no_descriptor_heap "$VKD3D_CONFIG"
}

test_dxvk_lowlatency_only_on_cachyos() {
  enable_proton_dxvk_lowlatency >/dev/null
  check_unset PROTON_DXVK_LOWLATENCY

  load_framework Proton-CachyOS-slr
  enable_proton_dxvk_lowlatency
  check_equals "on CachyOS" 1 "$PROTON_DXVK_LOWLATENCY"

  disable_proton_dxvk_lowlatency
  check_equals "off on CachyOS" 0 "$PROTON_DXVK_LOWLATENCY"

  load_framework "Proton-CachyOS Latest-x86_64_v3"
  enable_proton_dxvk_lowlatency
  check_equals "on the installed build name" 1 "$PROTON_DXVK_LOWLATENCY"
}

test_ffx_only_on_cachyos() {
  enable_proton_ffx3_upgrade >/dev/null
  enable_proton_ffx4_upgrade >/dev/null
  check_unset PROTON_FFX3_UPGRADE
  check_unset PROTON_FFX4_UPGRADE

  load_framework Proton-CachyOS-slr
  enable_proton_ffx3_upgrade
  enable_proton_ffx4_upgrade
  check_equals "FFX3 and FFX4 default" "1 1" "$PROTON_FFX3_UPGRADE $PROTON_FFX4_UPGRADE"

  enable_proton_ffx3_upgrade 3
  enable_proton_ffx4_upgrade 4
  check_equals "FFX3 and FFX4 on CachyOS" "3 4" "$PROTON_FFX3_UPGRADE $PROTON_FFX4_UPGRADE"
}

test_streamline_dlss_copy() {
  local umu_dir

  WINEPREFIX=$SANDBOX/pfx
  umu_dir=$WINEPREFIX/drive_c/windows/system32/umu
  mkdir -p "$umu_dir"
  echo sr >"$umu_dir/nvngx_dlss.dll"

  enable_proton_streamline_upgrade >/dev/null
  check_status "no Streamline bundle, no copy" 1 test -e "$umu_dir/streamline/nvngx_dlss.dll"

  mkdir "$umu_dir/streamline"
  echo old >"$umu_dir/streamline/nvngx_dlss.dll"
  enable_proton_streamline_upgrade >/dev/null
  check_equals "DLSS copied next to Streamline" sr "$(cat "$umu_dir/streamline/nvngx_dlss.dll")"
  check_status "no DLSS-D, none copied" 1 test -e "$umu_dir/streamline/nvngx_dlssd.dll"

  echo rr >"$umu_dir/nvngx_dlssd.dll"
  enable_proton_streamline_upgrade >/dev/null
  check_equals "DLSS-D copied next to Streamline" rr "$(cat "$umu_dir/streamline/nvngx_dlssd.dll")"
  check_status "copied, not linked" 1 test -L "$umu_dir/streamline/nvngx_dlss.dll"
  check_equals "the prefix keeps its DLLs" "sr rr" \
    "$(cat "$umu_dir/nvngx_dlss.dll" "$umu_dir/nvngx_dlssd.dll" | paste -sd ' ')"

  rm "$umu_dir/streamline/nvngx_dlss.dll"
  ln -s "$SANDBOX/missing/nvngx_dlss.dll" "$umu_dir/streamline/nvngx_dlss.dll"
  check_status "a failing copy" 0 enable_proton_streamline_upgrade
}

run_tests
