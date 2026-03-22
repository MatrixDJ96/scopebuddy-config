# Game helpers

The `helpers/game.sh` helpers: the game executable the launch command names.

## How it works

### The executable

`resolve_game_executable` parses `${command}` for the first absolute `/…/*.exe` path (any case)
and sets `GAME_FILENAME`, `GAME_DIRECTORY`, `GAME_EXECUTABLE`, and `SCB_GAME_NATIVE`
([launch kind](../architecture/loading-order.md#launch-kind)).

`replace_game_executable` without an argument leaves an empty `""` word in `${command}` where
the executable was, and `restore_game_executable` then returns 0 but leaves that word, so pass
the new path. `restore_game_executable` returns status 1, silent, when no swap came first.

## Reference

### Executable helpers

| Function                  | Purpose                                                           |
| ------------------------- | ----------------------------------------------------------------- |
| `resolve_game_executable` | Set `GAME_*` and `SCB_GAME_NATIVE` from `${command}`              |
| `replace_game_executable` | Swap `GAME_EXECUTABLE` for a new path inside `${command}`         |
| `restore_game_executable` | Revert to the executable captured on the first swap               |
