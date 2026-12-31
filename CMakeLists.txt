cmake_minimum_required(VERSION 3.20)
project(xbox_ps5_x1_native VERSION 0.2.0 LANGUAGES CXX)

set(CMAKE_EXPORT_COMPILE_COMMANDS ON)
option(XBOX_CORE_BUILD_TESTS "Build native core tests" ON)
find_package(Threads REQUIRED)

add_library(xbox_core STATIC
  native/src/xbox_core.cpp
  native/src/platform_capabilities.cpp
  native/src/controller_matrix.cpp
)
target_include_directories(xbox_core PUBLIC native/include)
target_compile_features(xbox_core PUBLIC cxx_std_17)
set_target_properties(xbox_core PROPERTIES CXX_EXTENSIONS OFF POSITION_INDEPENDENT_CODE ON)

add_library(engine_runtime STATIC
  native/src/engine_scheduler.cpp
  native/src/resource_pipeline.cpp
  native/src/aligned_buffer.cpp
)
target_include_directories(engine_runtime PUBLIC native/include)
target_compile_features(engine_runtime PUBLIC cxx_std_17)
target_link_libraries(engine_runtime PUBLIC Threads::Threads)
set_target_properties(engine_runtime PROPERTIES CXX_EXTENSIONS OFF POSITION_INDEPENDENT_CODE ON)

add_library(engine SHARED native/src/engine_c_api.cpp)
target_include_directories(engine PUBLIC native/include)
target_link_libraries(engine PRIVATE xbox_core engine_runtime)
target_compile_features(engine PUBLIC cxx_std_17)
target_compile_definitions(engine PRIVATE ENGINE_BUILD_SHARED)
set_target_properties(engine PROPERTIES CXX_EXTENSIONS OFF POSITION_INDEPENDENT_CODE ON OUTPUT_NAME engine)

if(ANDROID)
  target_sources(engine PRIVATE native/android/engine_jni.cpp)
endif()

if(MSVC)
  foreach(target xbox_core engine_runtime engine)
    target_compile_options(${target} PRIVATE /W4 /permissive-)
  endforeach()
else()
  foreach(target xbox_core engine_runtime engine)
    target_compile_options(${target} PRIVATE -Wall -Wextra -Wpedantic -Werror)
  endforeach()
endif()

if(XBOX_CORE_BUILD_TESTS AND NOT ANDROID)
  enable_testing()
  add_executable(xbox_core_test native/tests/xbox_core_test.cpp)
  target_link_libraries(xbox_core_test PRIVATE xbox_core)
  add_test(NAME xbox_core_test COMMAND xbox_core_test)

  add_executable(platform_capabilities_test native/tests/platform_capabilities_test.cpp)
  target_link_libraries(platform_capabilities_test PRIVATE xbox_core)
  add_test(NAME platform_capabilities_test COMMAND platform_capabilities_test)

  add_executable(controller_matrix_test native/tests/controller_matrix_test.cpp)
  target_link_libraries(controller_matrix_test PRIVATE xbox_core)
  add_test(NAME controller_matrix_test COMMAND controller_matrix_test)

  add_executable(engine_runtime_test native/tests/engine_runtime_test.cpp)
  target_link_libraries(engine_runtime_test PRIVATE engine engine_runtime)
  target_compile_definitions(engine_runtime_test PRIVATE ENGINE_USE_SHARED)
  add_test(NAME engine_runtime_test COMMAND engine_runtime_test)
endif()
