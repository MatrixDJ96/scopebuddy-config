# ScopeBuddy docs

Index of the docs: each line says when to read its file.

## Architecture

- [Loading order](architecture/loading-order.md): read before choosing which file a value goes
  in, or changing the profile defaults and the launch phases.
- [Framework](architecture/framework.md): read before adding a module, a constant, a global or
  a log line, or to find where a file lives.

## Helpers

- [Launcher](helpers/launcher.md): read before setting an `SCB_AUTO_*` toggle, or when a launch
  exits 1 on a display backend.
- [Game](helpers/game.md): read before swapping the executable, copying or downloading game
  files, or installing a downloaded component.

## How-to

- [Add a game](how-to/add-a-game.md): read before writing a game config.

## Pitfalls

- [Pitfalls](pitfalls.md): read when a config does not do what it says.
