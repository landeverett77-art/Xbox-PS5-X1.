#pragma once
#include <array>
#include <cstdint>
namespace xbox_core {
struct ControllerState {
  std::uint16_t buttons{0};
  std::uint8_t left_trigger{0}, right_trigger{0};
  std::int16_t left_x{0}, left_y{0}, right_x{0}, right_y{0};
};
struct ButtonMappingMatrix {
  std::array<std::uint16_t, 16> rows{};
  static ButtonMappingMatrix Identity() noexcept;
  std::uint16_t Apply(std::uint16_t source_buttons) const noexcept;
};
struct AxisTransformMatrix {
  static constexpr std::int32_t kOne = 1 << 16;
  std::array<std::array<std::int32_t, 4>, 4> values{};
  static AxisTransformMatrix Identity() noexcept;
  std::array<std::int16_t, 4> Apply(
      const std::array<std::int16_t, 4>& axes) const noexcept;
};
struct ControllerMatrixProfile {
  ButtonMappingMatrix buttons{ButtonMappingMatrix::Identity()};
  AxisTransformMatrix axes{AxisTransformMatrix::Identity()};
  std::uint16_t left_deadzone{0}, right_deadzone{0};
};
ControllerState ApplyControllerMatrix(const ControllerState& source,
    const ControllerMatrixProfile& profile) noexcept;
}  // namespace xbox_core
