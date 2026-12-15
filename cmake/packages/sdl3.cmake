find_package(SDL3 CONFIG REQUIRED)

add_library(vcpkg_sdl3 INTERFACE)

target_link_libraries(vcpkg_sdl3 INTERFACE
    SDL3::SDL3
)