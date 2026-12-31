cmake_minimum_required(VERSION 3.20)
project(xbox_ps5_x1_native VERSION 0.1.0 LANGUAGES CXX)

option(XBOX_CORE_BUILD_TESTS "Build native core tests" ON)

add_library(xbox_core STATIC
  native/src/xbox_core.cpp
)
target_include_directories(xbox_core PUBLIC native/include)
target_compile_features(xbox_core PUBLIC cxx_std_17)
set_target_properties(xbox_core PROPERTIES
  CXX_EXTENSIONS OFF
  POSITION_INDEPENDENT_CODE ON
)

if(MSVC)
  target_compile_options(xbox_core PRIVATE /W4 /permissive-)
else()
  target_compile_options(xbox_core PRIVATE -Wall -Wextra -Wpedantic -Werror)
endif()

if(XBOX_CORE_BUILD_TESTS)
  enable_testing()
  add_executable(xbox_core_test native/tests/xbox_core_test.cpp)
  target_link_libraries(xbox_core_test PRIVATE xbox_core)
  add_test(NAME xbox_core_test COMMAND xbox_core_test)
endif()
