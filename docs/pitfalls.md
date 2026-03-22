# Pitfalls

What makes a game config go wrong, as symptom, cause and what to do.

## A registry edit does not reach the prefix

Editing a value in a `.conf` after the first launch does not update the prefix:
`set_prefix_registry_value` is set-once, querying the value first and skipping the write if the
value exists, and `set_prefix_registry_values` inherits this per entry. Delete the registry
value or recreate the prefix.

## Gamescope and standalone MangoHud together

Gamescope and standalone MangoHud are mutually exclusive: do not `export MANGOHUD=1` in a
config that calls `enable_gamescope`. For an OpenGL game without gamescope, prepend the
`mangohud` wrapper to `command`: it preloads MangoHud's OpenGL shim (not on a command line
containing `cs2.sh` or `RiseOfTheTombRaider.sh`) and runs the command with `MANGOHUD=1`
whatever the config exported (the installed 0.8.4 wrapper takes `--dlsym` as a no-op).

## `SCB_PRE_COMMAND` runs only with gamescope

The launcher evaluates `SCB_PRE_COMMAND` immediately before it runs gamescope, so a config
running with `SCB_NOSCOPE=1`, the state the `scb` and `noscope` defaults apply (`gamemode` in
Game Mode), never sees it. A command that must run before the game starts belongs in the game
config body, which both paths source. `SCB_POST_COMMAND` sits on an `EXIT` trap the launcher
sets after the configs ran: it runs on both paths, but not when a config aborts the launch.
