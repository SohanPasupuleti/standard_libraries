PM_NAME=none
pm_available() { return 0; }
pm_update()    { :; }
pm_tool_pkg()  { echo; }
pm_lib_pkg()   { echo; }
pm_install()   { die "no package manager available"; }