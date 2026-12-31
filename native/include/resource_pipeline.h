#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <mutex>
#include <vector>

namespace xbox_core {

// Thread-safe two-slot staging area. Readers receive an owned snapshot, so a
// producer can safely reuse the inactive slot without invalidating readers.
class DoubleBufferedBytes final {
 public:
  void publish(std::vector<std::uint8_t> bytes);
  std::vector<std::uint8_t> snapshot() const;
  std::size_t size() const;

 private:
  mutable std::mutex mutex_;
  std::array<std::vector<std::uint8_t>, 2> slots_;
  std::size_t published_{0};
};

}  // namespace xbox_core
