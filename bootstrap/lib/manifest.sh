# Logical tool names, written as  logical:command-that-proves-it.
# A leading "?" marks a tool as optional (warn instead of fail).
TOOLS=(git:git cmake:cmake ninja:ninja clang:clang lld:ld.lld ccache:ccache uv:uv)
EXTRA_VERIFY=(clang++)

# Libraries used when LIB_SOURCE=system (vcpkg.json covers the vcpkg case)
LIBS=(sdl3 sqlite3)