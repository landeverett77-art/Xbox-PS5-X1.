#pragma once

#include <cstddef>

namespace xbox_core {

// Move-only, cache-line-friendly storage with a portable aligned allocator.
class AlignedBuffer final {
 public:
  explicit AlignedBuffer(std::size_t size, std::size_t alignment = 64);
  ~AlignedBuffer();

  AlignedBuffer(const AlignedBuffer&) = delete;
  AlignedBuffer& operator=(const AlignedBuffer&) = delete;
  AlignedBuffer(AlignedBuffer&& other) noexcept;
  AlignedBuffer& operator=(AlignedBuffer&& other) noexcept;

  void* data() noexcept { return data_; }
  const void* data() const noexcept { return data_; }
  std::size_t size() const noexcept { return size_; }
  std::size_t alignment() const noexcept { return alignment_; }
  explicit operator bool() const noexcept { return data_ != nullptr; }

 private:
  void* data_{nullptr};
  std::size_t size_{0};
  std::size_t alignment_{0};
};

}  // namespace xbox_core
