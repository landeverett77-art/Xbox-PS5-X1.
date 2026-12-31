#pragma once

#include <cstdint>
#include <string_view>

namespace xbox_core {

enum class ConsolePlatform : std::uint8_t {
  kUnknown = 0,
  kPlayStation3,
  kPlayStationPortable,
  kPlayStation4,
  kPlayStation5,
  kPlayStation5Pro,
  kXboxOne,
  kXboxSeriesS,
  kXboxSeriesX,
  kWindowsPc,
};

enum class PlatformFeature : std::uint64_t {
  kCellPpuSpu = 1ULL << 0,
  kSpuLocalStoreDma = 1ULL << 1,
  kRsxGcmGraphics = 1ULL << 2,
  kPspRemotePlayHost = 1ULL << 3,
  kPspSecondScreen = 1ULL << 4,
  kPspContentTransfer = 1ULL << 5,
  kAllegrexCpu = 1ULL << 6,
  kPspMediaEngine = 1ULL << 7,
  kPspGraphicsCore = 1ULL << 8,
  kJaguarCpu = 1ULL << 9,
  kGcnGraphics = 1ULL << 10,
  kZen2Cpu = 1ULL << 11,
  kRdna2Graphics = 1ULL << 12,
  kRdna3Graphics = 1ULL << 13,
  kUnifiedMemory = 1ULL << 14,
  kSsdStreaming = 1ULL << 15,
  kHardwareDecompression = 1ULL << 16,
  kTempestAudio = 1ULL << 17,
  kRayTracing = 1ULL << 18,
  kXboxOneEsram = 1ULL << 19,
  kDirect3D11 = 1ULL << 20,
  kDirect3D12 = 1ULL << 21,
  kDirectStorage = 1ULL << 22,
  kVelocityArchitecture = 1ULL << 23,
};

enum class AdapterAvailability : std::uint8_t {
  // Profile is descriptive only; no device connection is implied.
  kMetadataOnly = 0,
  // This repository has a portable implementation for the capability.
  kPortableBackendAvailable,
  // Requires the relevant licensed vendor SDK, hardware, and toolchain.
  kProprietarySdkRequired,
};

struct PlatformProfile {
  ConsolePlatform platform;
  std::string_view name;
  std::string_view generation;
  std::uint64_t features;
  AdapterAvailability adapter;
};

constexpr std::uint64_t FeatureBit(PlatformFeature feature) noexcept {
  return static_cast<std::uint64_t>(feature);
}

const PlatformProfile* GetPlatformProfile(ConsolePlatform platform) noexcept;
bool HasFeature(const PlatformProfile& profile,
                PlatformFeature feature) noexcept;
std::string_view PlatformName(ConsolePlatform platform) noexcept;
std::string_view AdapterAvailabilityName(
    AdapterAvailability availability) noexcept;

}  // namespace xbox_core
