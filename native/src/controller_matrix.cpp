#include "controller_matrix.h"
#include <algorithm>
#include <cstdint>
namespace xbox_core {
namespace {
std::int16_t ClampAxis(std::int64_t value) noexcept {
  return static_cast<std::int16_t>(std::clamp<std::int64_t>(value, -32768, 32767));
}
void ApplyRadialDeadzone(std::int16_t& x, std::int16_t& y,
                         std::uint16_t deadzone) noexcept {
  const auto bounded = std::min<std::uint32_t>(deadzone, 32767U);
  const std::int64_t xx=x, yy=y;
  const std::uint64_t mag2=static_cast<std::uint64_t>(xx*xx+yy*yy);
  const std::uint64_t dz2=static_cast<std::uint64_t>(bounded)*bounded;
  if (mag2 <= dz2) { x=0; y=0; }
}
}
ButtonMappingMatrix ButtonMappingMatrix::Identity() noexcept {
  ButtonMappingMatrix result{};
  for (std::size_t i=0;i<result.rows.size();++i)
    result.rows[i]=static_cast<std::uint16_t>(1U<<i);
  return result;
}
std::uint16_t ButtonMappingMatrix::Apply(std::uint16_t source) const noexcept {
  std::uint16_t result=0;
  for (std::size_t i=0;i<rows.size();++i)
    if (source & static_cast<std::uint16_t>(1U<<i)) result=static_cast<std::uint16_t>(result|rows[i]);
  return result;
}
AxisTransformMatrix AxisTransformMatrix::Identity() noexcept {
  AxisTransformMatrix result{};
  for (std::size_t i=0;i<4;++i) result.values[i][i]=kOne;
  return result;
}
std::array<std::int16_t,4> AxisTransformMatrix::Apply(
    const std::array<std::int16_t,4>& axes) const noexcept {
  std::array<std::int16_t,4> output{};
  for (std::size_t row=0;row<4;++row) {
    std::int64_t acc=0;
    for (std::size_t col=0;col<4;++col)
      acc+=static_cast<std::int64_t>(values[row][col])*axes[col];
    const std::int64_t rounded=acc>=0?acc+(kOne/2):acc-(kOne/2);
    output[row]=ClampAxis(rounded/kOne);
  }
  return output;
}
ControllerState ApplyControllerMatrix(const ControllerState& source,
    const ControllerMatrixProfile& profile) noexcept {
  ControllerState out=source;
  out.buttons=profile.buttons.Apply(source.buttons);
  const auto a=profile.axes.Apply({source.left_x,source.left_y,source.right_x,source.right_y});
  out.left_x=a[0]; out.left_y=a[1]; out.right_x=a[2]; out.right_y=a[3];
  ApplyRadialDeadzone(out.left_x,out.left_y,profile.left_deadzone);
  ApplyRadialDeadzone(out.right_x,out.right_y,profile.right_deadzone);
  return out;
}
}  // namespace xbox_core
