#!/usr/bin/env bash
# Test of scripts/helpers/proton.sh.

# shellcheck source=../lib.sh
source "$(dirname "$(realpath "$0")")/../lib.sh"

test_vkd3d_heap() {
  export VKD3D_CONFIG=dxr
  disable_proton_vkd3d_heap
  disable_proton_vkd3d_heap
  check_equals "opt-out added once" "dxr,no_descriptor_heap 0" \
    "$VKD3D_CONFIG $PROTON_VKD3D_DESCRIPTOR_HEAP"

  enable_proton_vkd3d_heap
  check_equals "opt-out removed, GE's NVIDIA switch on" "dxr 1" \
    "$VKD3D_CONFIG $PROTON_VKD3D_DESCRIPTOR_HEAP"

  export VKD3D_CONFIG=dxr,pipeline_library
  disable_proton_vkd3d_heap
  enable_proton_vkd3d_heap
  check_equals "other tokens kept" dxr,pipeline_library "$VKD3D_CONFIG"
  check_equals "IFS kept" $' \t\n' "$IFS"

  export VKD3D_CONFIG=no_descriptor_heap
  enable_proton_vkd3d_heap
  check_unset VKD3D_CONFIG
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

run_tests
