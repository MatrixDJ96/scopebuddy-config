# scopebuddy: the Bash framework and per-game configs ScopeBuddy sources at launch

The launcher `/usr/bin/scopebuddy` sources one entry point from this checkout in its own shell,
under `set -eo pipefail` without `-u`: there is no build, and an edit is live at the next launch
on every host that pulls it.
