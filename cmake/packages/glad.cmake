find_package(glad CONFIG REQUIRED)

add_library(vcpkg_glad INTERFACE)

target_link_libraries(vcpkg_glad INTERFACE
    glad::glad
)