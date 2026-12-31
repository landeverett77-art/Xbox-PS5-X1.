#include "engine_c_api.h"

#include <atomic>
#include <new>

struct EngineHandle {
  std::atomic<double> elapsed_seconds{0.0};
  std::atomic<bool> running{true};
};

extern "C" {

EngineHandle* engine_create(void) {
  return new (std::nothrow) EngineHandle{};
}

void engine_destroy(EngineHandle* handle) {
  if (handle == nullptr) return;
  handle->running.store(false, std::memory_order_release);
  delete handle;
}

void engine_tick(EngineHandle* handle, double delta_seconds) {
  if (handle == nullptr || !handle->running.load(std::memory_order_acquire)) return;
  if (delta_seconds <= 0.0) return;
  handle->elapsed_seconds.fetch_add(delta_seconds, std::memory_order_relaxed);
}

uint32_t engine_api_version(void) {
  return 1U;
}

}  // extern "C"
