#!/usr/bin/env bash
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/lib/common.sh"
source "$HERE/lib/manifest.sh"
source "$HERE/lib/pm_termux.sh"

TOOLS+=("?gfortran:gfortran")      # optional: Fortran kernels have a C++ fallback
LIB_SOURCE=system
bootstrap_main "$@"