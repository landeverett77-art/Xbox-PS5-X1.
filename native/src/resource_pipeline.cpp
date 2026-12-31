#include "resource_pipeline.h"

#include <utility>

namespace xbox_core {

void DoubleBufferedBytes::publish(std::vector<std::uint8_t> bytes) {
  std::lock_guard<std::mutex> lock(mutex_);
  const std::size_t next = published_ ^ 1U;
  slots_[next] = std::move(bytes);
  published_ = next;
}

std::vector<std::uint8_t> DoubleBufferedBytes::snapshot() const {
  std::lock_guard<std::mutex> lock(mutex_);
  return slots_[published_];
}

std::size_t DoubleBufferedBytes::size() const {
  std::lock_guard<std::mutex> lock(mutex_);
  return slots_[published_].size();
}

}  // namespace xbox_core
