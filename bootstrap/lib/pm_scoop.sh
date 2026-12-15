PM_NAME=scoop
SCOOP="${SCOOP:-$USERPROFILE\\scoop}"       # honor custom location, never override

_scoop() { powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "scoop $*"; }

native_path() { cygpath -u "$1"; }

pm_available() {
    local shims; shims="$(cygpath -u "$SCOOP")/shims"
    if [[ ! -f "$shims/scoop.ps1" ]]; then
        echo "scoop not found at $SCOOP. Run bootstrap/windows.ps1 first." >&2
        return 1
    fi
    export PATH="$shims:$PATH"
}

pm_update()  { _scoop update; }
pm_install() { _scoop install "$@"; }

pm_tool_pkg() {
    case "$1" in
        clang|lld) echo llvm ;;
        gfortran)  echo mingw ;;
        *)         echo "$1" ;;
    esac
}
pm_lib_pkg() { echo; }                       # Windows gets libraries from vcpkg

pm_install_vcpkg() {
    _scoop install vcpkg
    VCPKG_DIR="$SCOOP\\apps\\vcpkg\\current"
}

persist_env() {
    powershell.exe -NoProfile -Command \
        "[Environment]::SetEnvironmentVariable('$1', '$2', 'User')"
    info persisted "$1 (open a new terminal)"
}