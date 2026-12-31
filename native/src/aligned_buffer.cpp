#include "aligned_buffer.h"

#include <cstdint>
#include <limits>
#include <new>
#include <stdexcept>
#include <utility>

#if defined(_WIN32)
#include <malloc.h>
#else
#include <cstdlib>
#endif

namespace xbox_core {
namespace {
void* allocate_aligned(std::size_t size, std::size_t alignment) noexcept {
#if defined(_WIN32)
  return _aligned_malloc(size, alignment);
#else
  if (size > std::numeric_limits<std::size_t>::max() - (alignment - 1)) return nullptr;
  const std::size_t rounded = ((size + alignment - 1) / alignment) * alignment;
  return std::aligned_alloc(alignment, rounded);
#endif
}

void free_aligned(void* pointer) noexcept {
#if defined(_WIN32)
  _aligned_free(pointer);
#else
  std::free(pointer);
#endif
}
}  // namespace

AlignedBuffer::AlignedBuffer(std::size_t size, std::size_t alignment)
    : size_(size), alignment_(alignment) {
  if (size == 0 || alignment < sizeof(void*) ||
      (alignment & (alignment - 1)) != 0) {
    throw std::invalid_argument("AlignedBuffer requires non-zero size and power-of-two alignment");
  }
  data_ = allocate_aligned(size, alignment);
  if (data_ == nullptr) throw std::bad_alloc();
}

AlignedBuffer::~AlignedBuffer() {
  free_aligned(data_);
}

AlignedBuffer::AlignedBuffer(AlignedBuffer&& other) noexcept
    : data_(std::exchange(other.data_, nullptr)),
      size_(std::exchange(other.size_, 0)),
      alignment_(std::exchange(other.alignment_, 0)) {}

AlignedBuffer& AlignedBuffer::operator=(AlignedBuffer&& other) noexcept {
  if (this == &other) return *this;
  free_aligned(data_);
  data_ = std::exchange(other.data_, nullptr);
  size_ = std::exchange(other.size_, 0);
  alignment_ = std::exchange(other.alignment_, 0);
  return *this;
}

}  // namespace xbox_core
