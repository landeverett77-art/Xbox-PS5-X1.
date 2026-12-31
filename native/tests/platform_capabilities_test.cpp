#ifdef NDEBUG
#undef NDEBUG
#endif

#include "platform_capabilities.h"

#include <cassert>

using xbox_core::AdapterAvailability;
using xbox_core::ConsolePlatform;
using xbox_core::GetPlatformProfile;
using xbox_core::HasFeature;
using xbox_core::PlatformFeature;

int main() {
  const auto* ps3 = GetPlatformProfile(ConsolePlatform::kPlayStation3);
  assert(ps3 != nullptr);
  assert(HasFeature(*ps3, PlatformFeature::kCellPpuSpu));
  assert(HasFeature(*ps3, PlatformFeature::kSpuLocalStoreDma));
  assert(HasFeature(*ps3, PlatformFeature::kRsxGcmGraphics));
  assert(HasFeature(*ps3, PlatformFeature::kPspRemotePlayHost));
  assert(HasFeature(*ps3, PlatformFeature::kPspSecondScreen));
  assert(HasFeature(*ps3, PlatformFeature::kPspContentTransfer));
  assert(!HasFeature(*ps3, PlatformFeature::kTempestAudio));
  assert(ps3->adapter == AdapterAvailability::kProprietarySdkRequired);

  const auto* psp = GetPlatformProfile(ConsolePlatform::kPlayStationPortable);
  assert(psp != nullptr);
  assert(HasFeature(*psp, PlatformFeature::kAllegrexCpu));
  assert(HasFeature(*psp, PlatformFeature::kPspMediaEngine));
  assert(!HasFeature(*psp, PlatformFeature::kPspRemotePlayHost));

  const auto* ps4 = GetPlatformProfile(ConsolePlatform::kPlayStation4);
  assert(ps4 != nullptr);
  assert(HasFeature(*ps4, PlatformFeature::kJaguarCpu));
  assert(HasFeature(*ps4, PlatformFeature::kGcnGraphics));
  assert(HasFeature(*ps4, PlatformFeature::kUnifiedMemory));
  assert(!HasFeature(*ps4, PlatformFeature::kPspRemotePlayHost));
  assert(ps4->adapter == AdapterAvailability::kProprietarySdkRequired);

  const auto* ps5 = GetPlatformProfile(ConsolePlatform::kPlayStation5);
  assert(ps5 != nullptr);
  assert(HasFeature(*ps5, PlatformFeature::kZen2Cpu));
  assert(HasFeature(*ps5, PlatformFeature::kRdna2Graphics));
  assert(HasFeature(*ps5, PlatformFeature::kUnifiedMemory));
  assert(HasFeature(*ps5, PlatformFeature::kHardwareDecompression));
  assert(!HasFeature(*ps5, PlatformFeature::kPspRemotePlayHost));
  assert(!HasFeature(*ps5, PlatformFeature::kPspSecondScreen));
  assert(!HasFeature(*ps5, PlatformFeature::kPspContentTransfer));
  assert(ps5->adapter == AdapterAvailability::kProprietarySdkRequired);

  const auto* xbox_one = GetPlatformProfile(ConsolePlatform::kXboxOne);
  assert(xbox_one != nullptr);
  assert(HasFeature(*xbox_one, PlatformFeature::kXboxOneEsram));
  assert(HasFeature(*xbox_one, PlatformFeature::kDirect3D11));

  const auto* series_x = GetPlatformProfile(ConsolePlatform::kXboxSeriesX);
  assert(series_x != nullptr);
  assert(HasFeature(*series_x, PlatformFeature::kDirect3D12));
  assert(HasFeature(*series_x, PlatformFeature::kDirectStorage));
  assert(HasFeature(*series_x, PlatformFeature::kVelocityArchitecture));

  assert(GetPlatformProfile(ConsolePlatform::kUnknown) == nullptr);
  return 0;
}
