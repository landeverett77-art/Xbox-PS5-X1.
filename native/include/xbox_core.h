#pragma once

#include <cstdint>
#include <string_view>

namespace xbox_core {

// Stable, platform-neutral identity for the native engine.
inline constexpr std::uint32_t kApiVersion = 1;

enum class Platform : std::uint8_t {
  kUnknown = 0,
  kAndroid = 1,
  kWindows = 2,
  kLinux = 3,
};

struct RuntimeInfo {
  Platform platform;
  std::uint32_t api_version;
};

// Returns compile-time platform information without performing OS calls.
RuntimeInfo GetRuntimeInfo() noexcept;
std::string_view PlatformName(Platform platform) noexcept;

}  // namespace xbox_core
