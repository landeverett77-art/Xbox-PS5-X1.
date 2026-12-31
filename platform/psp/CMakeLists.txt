cmake_minimum_required(VERSION 3.11)
project(xbox_ps5_x1_psp C)

# Configure this directory with the PSPDEV toolchain:
#   psp-cmake -S platform/psp -B build/psp
#   cmake --build build/psp
#
# This is intentionally independent of the repository-root CMake project
# and preserves the existing PSPSDK Makefile build.

add_executable(${PROJECT_NAME}
    src/main.c
    src/psp_input.c
    src/psp_keymap.c
)

target_include_directories(${PROJECT_NAME} PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/include
)

target_compile_options(${PROJECT_NAME} PRIVATE
    -O2
    -G0
    -Wall
    -Wextra
    -std=c11
)

target_link_libraries(${PROJECT_NAME} PRIVATE
    pspdebug
    pspdisplay
    pspctrl
    pspkernel
)

create_pbp_file(
    TARGET ${PROJECT_NAME}
    TITLE "Xbox PS5 X1 PSP Dashboard"
    VERSION 01.00
)
