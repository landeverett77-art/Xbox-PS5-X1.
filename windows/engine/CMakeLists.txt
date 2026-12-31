# Reuse the shared C++ engine from a generated Flutter Windows runner.
set(XBOX_CORE_BUILD_TESTS OFF CACHE BOOL "Disable nested engine tests" FORCE)
add_subdirectory(
  "${CMAKE_CURRENT_LIST_DIR}/../.."
  "${CMAKE_CURRENT_BINARY_DIR}/xbox-native-engine"
)
