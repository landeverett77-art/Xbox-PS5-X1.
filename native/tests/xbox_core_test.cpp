#ifdef NDEBUG
#undef NDEBUG
#endif

#include "xbox_core.h"

#include <cassert>
#include <string_view>

int main() {
  const auto info = xbox_core::GetRuntimeInfo();
  assert(info.api_version == xbox_core::kApiVersion);
  assert(!xbox_core::PlatformName(info.platform).empty());

#if defined(__ANDROID__)
  assert(info.platform == xbox_core::Platform::kAndroid);
#elif defined(_WIN32)
  assert(info.platform == xbox_core::Platform::kWindows);
#elif defined(__linux__)
  assert(info.platform == xbox_core::Platform::kLinux);
#endif

  assert(xbox_core::PlatformName(xbox_core::Platform::kUnknown) ==
         std::string_view{"Unknown"});
  return 0;
}
