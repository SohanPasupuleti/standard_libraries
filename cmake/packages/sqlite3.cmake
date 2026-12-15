find_package(unofficial-sqlite3 CONFIG REQUIRED)

add_library(vcpkg_sqlite3 INTERFACE)

target_link_libraries(vcpkg_sqlite3 INTERFACE
    unofficial::sqlite3::sqlite3
)