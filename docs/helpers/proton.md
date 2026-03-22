# Proton helpers

The `helpers/proton.sh` helpers: Proton, DXVK and vkd3d-proton variables.

## Sections

- How it works: the CachyOS-only gate · sync · Wayland · DXVK and vkd3d low latency · vkd3d
  descriptor heaps · D7VK and d8vk
- Reference: Proton, DXVK and vkd3d

## How it works

### The CachyOS-only gate

The CachyOS-only helpers warn and skip the export when the tool path (`COMPAT_TOOL_PATH`) does
not contain `cachyos` in any case; the launch goes on.

### Sync

`enable_proton_ntsync` turns FSYNC off and leaves NTSYNC on, so a kernel with `/dev/ntsync`
runs NTSYNC and one without it Wine's server-side sync (both builds' `wineserver` read
`PROTON_NO_NTSYNC`); `disable_proton_ntsync` turns FSYNC on and NTSYNC off.

### Wayland

Both builds switch to the Wayland driver only when `WAYLAND_DISPLAY` is set, and both let a
`PROTON_USE_WAYLAND` from the launch options win over `PROTON_ENABLE_WAYLAND`. The builds
differ on the Steam overlay and on Steam Input under Wayland
([CachyOS and GE](../proton/builds.md#cachyos-and-ge)).

### DXVK and vkd3d low latency

Enabling `PROTON_DXVK_LOWLATENCY` on CachyOS installs that build's `dxvk-low-latency` DXVK in
place of the stock one (a non-zero `PROTON_DXVK_SAREK` wins, as does the Sarek DXVK the build
turns on by itself when the primary GPU lacks Vulkan 1.3 with `descriptorIndexing`, unless
`PROTON_DXVK_SAREK=0`), sets `DXVK_ASYNC=0` with `dxvk.enableAsync=False`, and turns on its
`dxvkllasync` tuning: DXVK compiler threads at the CPU count minus two (minus one on 3–4 CPUs,
all of them on 1–2) and the graphics pipeline library on `Auto`.

`PROTON_VKD3D_LOWLATENCY=1` installs the build's `vkd3d-low-latency` vkd3d-proton in place of
the stock one, the D3D12 counterpart of `PROTON_DXVK_LOWLATENCY`.

### vkd3d descriptor heaps

The vkd3d-heap helpers edit the comma-separated `VKD3D_CONFIG` list in place, keeping the
tokens it already holds (launch options, an earlier layer); Proton appends
`force_bindless_texel_buffer` after the configs run, and only when `STEAM_COMPAT_CONFIG` or
`PROTON_ADD_CONFIG` names `vkd3dbindlesstb`.

The native `VK_EXT_descriptor_heap` path avoids Xid 109 crashes on NVIDIA Blackwell (RTX 50xx)
with driver 595+. It is vkd3d-proton's default in both [tested
builds](../proton/builds.md#tested-versions), with `no_descriptor_heap` as the opt-out; GE
turns it off on NVIDIA's driver, against DX12 scenes rendered black but for the HUD, unless
`PROTON_VKD3D_DESCRIPTOR_HEAP` is `1`. `enable_proton_vkd3d_heap` drops `no_descriptor_heap`
and sets that variable to `1`, `disable_proton_vkd3d_heap` adds the opt-out and sets it to `0`.
Confirm which path a game took by launching with `VKD3D_DEBUG=info`: the log shows
`VK_EXT_descriptor_heap enabled`, or GE's `Disabling VK_EXT_descriptor_heap on NVIDIA` line.

### D7VK and d8vk

`enable_proton_d7vk` runs DirectDraw and D3D7 through D7VK's `ddraw.dll`, and
`enable_proton_dxvk_d3d8` runs D3D8 through DXVK's d8vk. Each helper exports CachyOS's switch
and GE's opt-out, and a build ignores the variable it does not read
([CachyOS and GE](../proton/builds.md#cachyos-and-ge)).

## Reference

### Proton, DXVK and vkd3d

| Function                                                                 | Exports                                                                          | Builds       |
| ------------------------------------------------------------------------ | -------------------------------------------------------------------------------- | ------------ |
| `enable_proton_wow64` / `disable_proton_wow64`                           | `PROTON_USE_WOW64` 1 / 0                                                         | both         |
| `enable_proton_ntsync` / `disable_proton_ntsync`                         | `PROTON_NO_FSYNC` + `PROTON_NO_NTSYNC` 1/0 / 0/1                                 | both         |
| `enable_proton_wayland` / `disable_proton_wayland`                       | `PROTON_ENABLE_WAYLAND` 1 / 0                                                    | both         |
| `enable_proton_dxvk_lowlatency` / `disable_proton_dxvk_lowlatency`       | `PROTON_DXVK_LOWLATENCY` 1 / 0                                                   | CachyOS only |
| `enable_proton_vkd3d_lowlatency` / `disable_proton_vkd3d_lowlatency`     | `PROTON_VKD3D_LOWLATENCY` 1 / 0                                                  | CachyOS only |
| `enable_proton_vkd3d_heap` / `disable_proton_vkd3d_heap`                 | `PROTON_VKD3D_DESCRIPTOR_HEAP` 1 / 0 + `VKD3D_CONFIG` `no_descriptor_heap`       | both         |
| `enable_proton_dxvk_d3d8` / `disable_proton_dxvk_d3d8`                   | `PROTON_DXVK_D3D8` 1 / 0 + `PROTON_NO_D8VK` 0 / 1                                | both         |
| `enable_proton_d7vk` / `disable_proton_d7vk`                             | `PROTON_D7VK_DDRAW` 1 / 0 + `PROTON_NO_D7VK` 0 / 1                               | both         |
