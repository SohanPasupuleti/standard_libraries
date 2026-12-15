PM_NAME=pkg
BOOTSTRAP_RC="$HOME/.bashrc"

pm_available()    { have pkg; }
pm_update()       { pkg upgrade -y; }
pm_install()      { pkg install -y "$@"; }
pm_is_installed() { dpkg -s "$1" >/dev/null 2>&1; }

pm_tool_pkg() {
    case "$1" in
        gfortran) echo ;;                     # check `pkg search fortran`; optional here
        *)        echo "$1" ;;
    esac
}
pm_lib_pkg() {
    case "$1" in
        sdl3)    echo sdl3 ;;                 # verify with `pkg search sdl`
        sqlite3) echo sqlite ;;
        *)       echo ;;
    esac
}