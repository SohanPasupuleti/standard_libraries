#!/usr/bin/env bash
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/lib/common.sh"
source "$HERE/lib/manifest.sh"
source "$HERE/lib/pm_scoop.sh"

TOOLS+=(gfortran:gfortran)
LIB_SOURCE=vcpkg
bootstrap_main "$@"