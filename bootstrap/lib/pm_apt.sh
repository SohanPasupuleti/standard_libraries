PM_NAME=apt
SUDO=""; if (( EUID != 0 )); then SUDO="sudo"; fi
_refreshed=0

_refresh() { (( _refreshed )) && return 0; $SUDO apt-get update; _refreshed=1; }

pm_available() {
    have apt-get || return 1
    [[ -z $SUDO ]] || have sudo || { echo "need root or sudo" >&2; return 1; }
}

pm_update()       { _refresh; $SUDO apt-get upgrade -y; }
pm_install()      { _refresh; $SUDO apt-get install -y "$@"; }
pm_is_installed() { dpkg -s "$1" >/dev/null 2>&1; }

pm_tool_pkg() {
    case "$1" in
        ninja) echo ninja-build ;;
        uv)    echo ;;                        # not in apt: install via astral.sh
        *)     echo "$1" ;;                   # git cmake clang lld ccache gfortran
    esac
}
pm_lib_pkg() {
    case "$1" in
        sdl3)    echo libsdl3-dev ;;          # older releases lack it: use --vcpkg
        sqlite3) echo libsqlite3-dev ;;
        *)       echo ;;
    esac
}