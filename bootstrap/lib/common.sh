# Sourced, never executed. Backend contract (defined in lib/pm_*.sh):
#   PM_NAME                 display name
#   pm_available            0 if usable (may fix PATH); print reason to stderr if not
#   pm_update               upgrade the package manager's index/packages
#   pm_tool_pkg <logical>   print package name for a tool, empty if none
#   pm_lib_pkg  <logical>   print package name for a dev library, empty if none
#   pm_install  <pkg...>    install packages
# Optional overrides:
#   pm_is_installed <pkg>   0 if already installed
#   pm_install_vcpkg        install vcpkg and set VCPKG_DIR
#   native_path <path>      convert an env-var path to a path bash can test
#   persist_env NAME VALUE  persist an environment variable

CHECK_ONLY=0
UPGRADE=0
FORCE_VCPKG=0
LIB_SOURCE=system        # system | vcpkg  (entry scripts set this)

have()    { command -v "$1" >/dev/null 2>&1; }
die()     { echo "ERROR: $*" >&2; exit 1; }
section() { printf '\n<< %s >>\n' "$*"; }
info()    { printf '  %-15s %s\n' "$1" "${*:2}"; }

# ---- defaults a backend may override -------------------------------------
native_path() { printf '%s' "$1"; }

persist_env() {
    local rc="${BOOTSTRAP_RC:-$HOME/.profile}" line="export $1=\"$2\""
    grep -qxF "$line" "$rc" 2>/dev/null || echo "$line" >> "$rc"
    info persisted "$1 in $rc (open a new shell)"
}

# ---- argument parsing ----------------------------------------------------
parse_args() {
    local arg
    for arg in "$@"; do
        case "$arg" in
            --check)   CHECK_ONLY=1 ;;
            --upgrade) UPGRADE=1 ;;
            --vcpkg)   FORCE_VCPKG=1 ;;
            -h|--help) echo "usage: $0 [--check] [--upgrade] [--vcpkg]"; exit 0 ;;
            *) echo "Unknown option: $arg" >&2; exit 2 ;;
        esac
    done
}

# "?logical:cmd" -> E_OPT, E_LOGICAL, E_CMD
parse_entry() {
    local e="$1"; E_OPT=0
    if [[ $e == \?* ]]; then E_OPT=1; e="${e#\?}"; fi
    E_LOGICAL="${e%%:*}"
    E_CMD="${e##*:}"
}

# ---- steps ---------------------------------------------------------------
install_tools() {
    section "TOOLS ($PM_NAME)"
    local entry pkg
    for entry in "${TOOLS[@]}"; do
        parse_entry "$entry"
        if have "$E_CMD"; then
            info skip "$E_LOGICAL ($E_CMD already on PATH)"; continue
        fi
        pkg="$(pm_tool_pkg "$E_LOGICAL")"
        if [[ -z $pkg ]]; then
            info UNAVAILABLE "$E_LOGICAL (no $PM_NAME package; install manually)"; continue
        fi
        if (( CHECK_ONLY )); then
            info "WOULD INSTALL" "$E_LOGICAL -> $pkg"
        else
            info install "$E_LOGICAL -> $pkg"
            pm_install "$pkg" || die "failed to install $pkg"
        fi
    done
}

install_system_libs() {
    section "LIBRARIES (system: $PM_NAME)"
    local lib pkg
    for lib in "${LIBS[@]}"; do
        pkg="$(pm_lib_pkg "$lib")"
        if [[ -z $pkg ]]; then
            info UNAVAILABLE "$lib (no $PM_NAME package; try --vcpkg)"; continue
        fi
        if declare -F pm_is_installed >/dev/null && pm_is_installed "$pkg"; then
            info skip "$lib ($pkg installed)"
        elif (( CHECK_ONLY )); then
            info "WOULD INSTALL" "$lib -> $pkg"
        else
            info install "$lib -> $pkg"
            pm_install "$pkg" || die "failed to install $pkg"
        fi
    done
}

ensure_vcpkg() {
    section "LIBRARIES (vcpkg)"
    if [[ -n "${VCPKG_ROOT:-}" && -d "$(native_path "$VCPKG_ROOT")" ]]; then
        info skip "vcpkg (VCPKG_ROOT=$VCPKG_ROOT)"; return
    fi
    if (( CHECK_ONLY )); then
        info "WOULD INSTALL" "vcpkg and set VCPKG_ROOT"; return
    fi
    if declare -F pm_install_vcpkg >/dev/null; then
        pm_install_vcpkg                      # sets VCPKG_DIR
    else
        have git || die "git is required to fetch vcpkg"
        VCPKG_DIR="$HOME/.vcpkg"
        [[ -d $VCPKG_DIR ]] || git clone https://github.com/microsoft/vcpkg "$VCPKG_DIR"
        "$VCPKG_DIR/bootstrap-vcpkg.sh" -disableMetrics
    fi
    export VCPKG_ROOT="$VCPKG_DIR"
    persist_env VCPKG_ROOT "$VCPKG_DIR"
}

install_libs() {
    if [[ $LIB_SOURCE == vcpkg ]] || (( FORCE_VCPKG )); then
        ensure_vcpkg
    else
        install_system_libs
    fi
}

verify() {
    section "VERIFYING"
    local missing=0 entry cmd
    for entry in "${TOOLS[@]}"; do
        parse_entry "$entry"
        if have "$E_CMD"; then
            info ok "$E_CMD"
        elif (( E_OPT )); then
            info "optional-miss" "$E_CMD"
        else
            info MISSING "$E_CMD"; missing=1
        fi
    done
    for cmd in "${EXTRA_VERIFY[@]}"; do
        if have "$cmd"; then info ok "$cmd"; else info MISSING "$cmd"; missing=1; fi
    done
    return $missing
}

bootstrap_main() {
    parse_args "$@"
    pm_available || die "package manager '$PM_NAME' is not usable"
    echo "Package manager: $PM_NAME   Library source: $LIB_SOURCE"

    if (( UPGRADE && !CHECK_ONLY )); then
        section "UPDATING ($PM_NAME)"
        pm_update
    fi

    install_tools
    install_libs
    verify
}