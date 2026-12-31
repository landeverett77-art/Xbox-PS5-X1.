cmake_minimum_required(VERSION 3.20)
project(xbox_ps5_x1_native VERSION 0.2.0 LANGUAGES CXX)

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

add_library(engine SHARED
  native/src/engine_c_api.cpp
  native/src/engine_scheduler.cpp
  native/src/resource_pipeline.cpp
)
target_include_directories(engine PUBLIC native/include)
target_link_libraries(engine PRIVATE xbox_core)
target_compile_features(engine PUBLIC cxx_std_17)
target_compile_definitions(engine PRIVATE ENGINE_BUILD_SHARED)
set_target_properties(engine PROPERTIES
  CXX_EXTENSIONS OFF
  POSITION_INDEPENDENT_CODE ON
  OUTPUT_NAME engine
)

if(ANDROID)
  target_sources(engine PRIVATE native/android/engine_jni.cpp)
endif()

if(MSVC)
  target_compile_options(xbox_core PRIVATE /W4 /permissive-)
  target_compile_options(engine PRIVATE /W4 /permissive-)
else()
  target_compile_options(xbox_core PRIVATE -Wall -Wextra -Wpedantic -Werror)
  target_compile_options(engine PRIVATE -Wall -Wextra -Wpedantic -Werror)
endif()

if(XBOX_CORE_BUILD_TESTS AND NOT ANDROID)
  enable_testing()
  add_executable(xbox_core_test native/tests/xbox_core_test.cpp)
  target_link_libraries(xbox_core_test PRIVATE xbox_core)
  add_test(NAME xbox_core_test COMMAND xbox_core_test)

  add_executable(engine_runtime_test native/tests/engine_runtime_test.cpp)
  target_link_libraries(engine_runtime_test PRIVATE engine)
  add_test(NAME engine_runtime_test COMMAND engine_runtime_test)
endif()
