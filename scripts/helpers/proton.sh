# Variables for Proton, DXVK and vkd3d-proton, VKD3D_CONFIG included.

# __proton_cachyos <variable>: 1, with a warning naming <variable>, off Proton-CachyOS.
__proton_cachyos() {
  if [[ ${COMPAT_TOOL_PATH,,} == *cachyos* ]]; then
    return 0
  fi

  scb_log_warning "${1} requires Proton-CachyOS"
  return 1
}

# _require_proton_cachyos <variable> <value>
_require_proton_cachyos() {
  if __proton_cachyos "${1}"; then
    export "${1}=${2}"
  fi
}

_vkd3d_config_add() {
  local token="$1"

  if [[ ",${VKD3D_CONFIG}," != *",${token},"* ]]; then
    export VKD3D_CONFIG="${VKD3D_CONFIG:+${VKD3D_CONFIG},}${token}"
  fi
}

_vkd3d_config_remove() {
  local token="$1"
  local out="" field
  local IFS=','

  for field in ${VKD3D_CONFIG}; do
    if [[ ${field} == "${token}" ]]; then
      continue
    fi

    out="${out:+${out},}${field}"
  done

  if [[ -n ${out} ]]; then
    export VKD3D_CONFIG="${out}"
  else
    unset VKD3D_CONFIG
  fi
}

enable_proton_wow64() {
  export PROTON_USE_WOW64=1
}

disable_proton_wow64() {
  export PROTON_USE_WOW64=0
}

enable_proton_ntsync() {
  export PROTON_NO_FSYNC=1
  export PROTON_NO_NTSYNC=0
}

disable_proton_ntsync() {
  export PROTON_NO_FSYNC=0
  export PROTON_NO_NTSYNC=1
}

enable_proton_wayland() {
  export PROTON_ENABLE_WAYLAND=1
}

disable_proton_wayland() {
  __proton_wayland_suspended=""
  export PROTON_ENABLE_WAYLAND=0
}

enable_proton_dxvk_lowlatency() {
  _require_proton_cachyos "PROTON_DXVK_LOWLATENCY" 1
}

disable_proton_dxvk_lowlatency() {
  _require_proton_cachyos "PROTON_DXVK_LOWLATENCY" 0
}

enable_proton_vkd3d_lowlatency() {
  _require_proton_cachyos "PROTON_VKD3D_LOWLATENCY" 1
}

disable_proton_vkd3d_lowlatency() {
  _require_proton_cachyos "PROTON_VKD3D_LOWLATENCY" 0
}

enable_proton_vkd3d_heap() {
  _vkd3d_config_remove no_descriptor_heap
  export PROTON_VKD3D_DESCRIPTOR_HEAP=1
}

disable_proton_vkd3d_heap() {
  _vkd3d_config_add no_descriptor_heap
  export PROTON_VKD3D_DESCRIPTOR_HEAP=0
}

# CachyOS opts in to d8vk and D7VK, GE opts out of them.
enable_proton_dxvk_d3d8() {
  export PROTON_DXVK_D3D8=1
  export PROTON_NO_D8VK=0
}

disable_proton_dxvk_d3d8() {
  export PROTON_DXVK_D3D8=0
  export PROTON_NO_D8VK=1
}

enable_proton_d7vk() {
  export PROTON_D7VK_DDRAW=1
  export PROTON_NO_D7VK=0
}

disable_proton_d7vk() {
  export PROTON_D7VK_DDRAW=0
  export PROTON_NO_D7VK=1
}
