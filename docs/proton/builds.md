# Proton builds

The ScopeBuddy and Proton builds this checkout is tested with, and where Proton-CachyOS
(CachyOS) and Proton-GE (GE) differ for the variables the helpers export.

## How it works

### Steam overlay on Wayland

GE loads its `steam-overlay-wayland` Vulkan layer when Steam preloads the overlay and
`winex11.drv` stays available, its `win32u.so` loading the overlay bridge from
`liblsteamclient_overlay_bridge.so.1`; CachyOS has neither.

## Reference

### Tested versions

Update this table when ScopeBuddy or Proton is upgraded.

| Component           | Version                                                                                                                  |
| ------------------- | ------------------------------------------------------------------------------------------------------------------------ |
| ScopeBuddy launcher | `ScopeBuddy-1.5.1-2.fc45.noarch` (the launcher prints 1.5.0)                                                             |
| Proton-CachyOS      | `cachyos-11.0-20261204-slr` (vkd3d-proton 3.2.0, DXVK `v3.2.1-9-g882df4655e72c71-pcos`)                                  |
| Proton-GE           | `GE-Proton11-20` (vkd3d-proton `v3.2-4-gf5210c14b-GE-Proton(dirty)`, DXVK `v3.2.1-11-g104cf5c72298db7-GE-Proton(dirty)`) |

Read the installed build id from `version` in each compatibility-tool directory, and the
component versions from the `vkd3d-proton` and `dxvk` DLLs those directories ship.

### CachyOS and GE

| Topic                                              | Proton-CachyOS                                                                                                                                                                  | Proton-GE                                                                                                       |
| -------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------- |
| Steam overlay on Wayland                           | none: no overlay layer, no bridge                                                                                                                                               | works ([Steam overlay on Wayland](#steam-overlay-on-wayland))                                                   |
| Steam Input on Wayland                             | its source says it does not work                                                                                                                                                | seen working                                                                                                    |
| DualSense in an XInput-only game                   | no XInput fallback: the game sees no pad (Assassin's Creed II, measured 2026-12-04)                                                                                             | `PROTON_SONY_AUTO_XINPUT=1` (off for listed games): Wine adds an XInput pad for a Sony pad on hidraw            |
| DXVK and vkd3d low latency, FFX3, FFX4             | `PROTON_DXVK_LOWLATENCY`, `PROTON_VKD3D_LOWLATENCY`, `PROTON_FFX3_UPGRADE`, `PROTON_FFX4_UPGRADE`                                                                               | CachyOS only: the helpers skip the export ([the CachyOS-only gate](../helpers/proton.md#the-cachyos-only-gate)) |
| FSR4 upgrade (`PROTON_FSR4_UPGRADE`)               | on by default, so only `disable_proton_fsr4_upgrade` or a version changes anything                                                                                              | read; GE's `PROTON_FSR3_UPGRADE` reaches no reader                                                              |
| Streamline upgrade (`PROTON_STREAMLINE_UPGRADE`)   | none                                                                                                                                                                            | read, with the DLSS upgrade on                                                                                  |
| D7VK and d8vk                                      | opt-in: `PROTON_D7VK_DDRAW`, `PROTON_DXVK_D3D8`                                                                                                                                 | on by default (D7VK for 32-bit ddraw); opt-out: `PROTON_NO_D7VK`, `PROTON_NO_D8VK`                              |
| cnc-ddraw for 32-bit ddraw                         | none                                                                                                                                                                            | opt-in: `PROTON_USE_CNC_DDRAW` ([DirectDraw wrappers](variables.md#directdraw-wrappers))                        |
| Sarek DXVK (1.15.0)                                | when the primary GPU lacks Vulkan 1.3 with `descriptorIndexing`, or under `PROTON_DXVK_SAREK=1` ([DXVK and vkd3d low latency](../helpers/proton.md#dxvk-and-vkd3d-low-latency)) | none                                                                                                            |
| HDR aliases and `PROTON_FORCE_HDR` ([HDR](hdr.md)) | none                                                                                                                                                                            | `PROTON_ENABLE_HDR`, `PROTON_USE_HDR`, `PROTON_FORCE_HDR`                                                       |
| `PROTONFIXES_DISABLE`                              | skips the fixes on a value other than `0`                                                                                                                                       | skips the fixes on a value other than `0`                                                                       |
