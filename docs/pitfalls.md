# Pitfalls

What makes a game config go wrong, as symptom, cause and what to do.

## A symlinked directory loses its contents

`symlink_directory` runs `rm -rf` on the target every call when the source exists. Do not point
it at a directory with unrelated contents.

## A save folder is not linked

`WINDOWS_USER_PATH` / `WINDOWS_ROAMING_PATH` resolve only when the dual-boot Windows partition
is mounted at `/run/media/$USER/Windows`. `symlink_directory` no-ops with a warning when the
source is missing, and warns when the link cannot be made, so the game still launches; mount
the partition and launch again.
