#include "platform_capabilities.h"

#include <array>
#include <initializer_list>

namespace xbox_core {
namespace {

constexpr std::uint64_t Bits(std::initializer_list<PlatformFeature> features) {
  std::uint64_t result = 0;
  for (const auto feature : features) {
    result |= FeatureBit(feature);
  }
  return result;
}

// These are capability families, not a claim that this application has
// connected to a console or loaded its proprietary SDK.
constexpr std::array<PlatformProfile, 9> kProfiles{{
    {ConsolePlatform::kPlayStation3, "PlayStation 3", "Cell / RSX",
     Bits({PlatformFeature::kCellPpuSpu, PlatformFeature::kSpuLocalStoreDma,
           PlatformFeature::kRsxGcmGraphics, PlatformFeature::kPspRemotePlayHost,
           PlatformFeature::kPspSecondScreen, PlatformFeature::kPspContentTransfer}),
     AdapterAvailability::kProprietarySdkRequired},
    {ConsolePlatform::kPlayStationPortable, "PlayStation Portable", "Allegrex / Media Engine",
     Bits({PlatformFeature::kAllegrexCpu, PlatformFeature::kPspMediaEngine,
           PlatformFeature::kPspGraphicsCore}),
     AdapterAvailability::kProprietarySdkRequired},
    {ConsolePlatform::kPlayStation4, "PlayStation 4", "Jaguar / GCN",
     Bits({PlatformFeature::kJaguarCpu, PlatformFeature::kGcnGraphics,
           PlatformFeature::kUnifiedMemory}),
     AdapterAvailability::kProprietarySdkRequired},
    {ConsolePlatform::kPlayStation5, "PlayStation 5", "Zen 2 / RDNA 2",
     Bits({PlatformFeature::kZen2Cpu, PlatformFeature::kRdna2Graphics,
           PlatformFeature::kUnifiedMemory, PlatformFeature::kSsdStreaming,
           PlatformFeature::kHardwareDecompression, PlatformFeature::kTempestAudio,
           PlatformFeature::kRayTracing}),
     AdapterAvailability::kProprietarySdkRequired},
    {ConsolePlatform::kPlayStation5Pro, "PlayStation 5 Pro", "Zen 2 / enhanced RDNA family",
     Bits({PlatformFeature::kZen2Cpu, PlatformFeature::kRdna3Graphics,
           PlatformFeature::kUnifiedMemory, PlatformFeature::kSsdStreaming,
           PlatformFeature::kHardwareDecompression, PlatformFeature::kTempestAudio,
           PlatformFeature::kRayTracing}),
     AdapterAvailability::kProprietarySdkRequired},
    {ConsolePlatform::kXboxOne, "Xbox One", "AMD Jaguar / GCN",
     Bits({PlatformFeature::kJaguarCpu, PlatformFeature::kGcnGraphics,
           PlatformFeature::kUnifiedMemory, PlatformFeature::kXboxOneEsram,
           PlatformFeature::kDirect3D11}),
     AdapterAvailability::kProprietarySdkRequired},
    {ConsolePlatform::kXboxSeriesS, "Xbox Series S", "Zen 2 / RDNA 2",
     Bits({PlatformFeature::kZen2Cpu, PlatformFeature::kRdna2Graphics,
           PlatformFeature::kUnifiedMemory, PlatformFeature::kDirect3D12,
           PlatformFeature::kDirectStorage, PlatformFeature::kVelocityArchitecture,
           PlatformFeature::kRayTracing}),
     AdapterAvailability::kProprietarySdkRequired},
    {ConsolePlatform::kXboxSeriesX, "Xbox Series X", "Zen 2 / RDNA 2",
     Bits({PlatformFeature::kZen2Cpu, PlatformFeature::kRdna2Graphics,
           PlatformFeature::kUnifiedMemory, PlatformFeature::kDirect3D12,
           PlatformFeature::kDirectStorage, PlatformFeature::kVelocityArchitecture,
           PlatformFeature::kRayTracing}),
     AdapterAvailability::kProprietarySdkRequired},
    {ConsolePlatform::kWindowsPc, "Windows PC", "Host platform",
     Bits({PlatformFeature::kDirect3D11, PlatformFeature::kDirect3D12}),
     AdapterAvailability::kPortableBackendAvailable},
}};

}  // namespace

const PlatformProfile* GetPlatformProfile(ConsolePlatform platform) noexcept {
  for (const auto& profile : kProfiles) {
    if (profile.platform == platform) {
      return &profile;
    }
  }
  return nullptr;
}

bool HasFeature(const PlatformProfile& profile,
                PlatformFeature feature) noexcept {
  return (profile.features & FeatureBit(feature)) != 0;
}

std::string_view PlatformName(ConsolePlatform platform) noexcept {
  const auto* profile = GetPlatformProfile(platform);
  return profile == nullptr ? std::string_view{"Unknown"} : profile->name;
}

std::string_view AdapterAvailabilityName(
    AdapterAvailability availability) noexcept {
  switch (availability) {
    case AdapterAvailability::kMetadataOnly:
      return "Metadata only";
    case AdapterAvailability::kPortableBackendAvailable:
      return "Portable backend available";
    case AdapterAvailability::kProprietarySdkRequired:
      return "Proprietary SDK required";
  }
  return "Unknown";
}

}  // namespace xbox_core
