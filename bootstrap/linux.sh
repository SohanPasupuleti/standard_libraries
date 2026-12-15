#!/usr/bin/env bash
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/lib/common.sh"
source "$HERE/lib/manifest.sh"

if   have apt-get; then PM=apt      # add: have pacman -> pacman, have dnf -> dnf
else                    PM=none
fi
source "$HERE/lib/pm_$PM.sh"

TOOLS+=(gfortran:gfortran)
if [[ $PM == none ]]; then LIB_SOURCE=vcpkg; else LIB_SOURCE=system; fi
bootstrap_main "$@"