#include "xbox_core.h"

namespace xbox_core {

RuntimeInfo GetRuntimeInfo() noexcept {
#if defined(__ANDROID__)
  constexpr auto platform = Platform::kAndroid;
#elif defined(_WIN32)
  constexpr auto platform = Platform::kWindows;
#elif defined(__linux__)
  constexpr auto platform = Platform::kLinux;
#else
  constexpr auto platform = Platform::kUnknown;
#endif
  return {platform, kApiVersion};
}

std::string_view PlatformName(Platform platform) noexcept {
  switch (platform) {
    case Platform::kAndroid: return "Android";
    case Platform::kWindows: return "Windows";
    case Platform::kLinux: return "Linux";
    case Platform::kUnknown: return "Unknown";
  }
  return "Unknown";
}

}  // namespace xbox_core
