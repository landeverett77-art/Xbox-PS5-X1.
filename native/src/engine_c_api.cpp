#include "engine_c_api.h"

#include "engine_scheduler.h"

#include <atomic>
#include <cmath>
#include <condition_variable>
#include <cstring>
#include <memory>
#include <mutex>
#include <new>
#include <string>

struct EngineHandle {
  EngineHandle() : scheduler(0) {}

  xbox_core::JobScheduler scheduler;
  std::atomic<double> elapsed_seconds{0.0};
  std::mutex callback_mutex;
  std::condition_variable callback_idle;
  EngineEventCallback callback{nullptr};
  void* callback_user_data{nullptr};
  std::size_t callbacks_in_flight{0};
};

namespace {
void deliver_event(EngineHandle* handle, int32_t code, const std::string& message) {
  EngineEventCallback callback = nullptr;
  void* user_data = nullptr;
  {
    std::lock_guard<std::mutex> lock(handle->callback_mutex);
    callback = handle->callback;
    user_data = handle->callback_user_data;
    if (callback == nullptr) return;
    ++handle->callbacks_in_flight;
  }

  auto payload = std::unique_ptr<char[]>(new (std::nothrow) char[message.size() + 1]);
  if (payload) {
    std::memcpy(payload.get(), message.c_str(), message.size() + 1);
    callback(code, payload.get(), user_data);
    // Ownership transfers to the callback, which must call engine_free_string.
    payload.release();
  }

  {
    std::lock_guard<std::mutex> lock(handle->callback_mutex);
    --handle->callbacks_in_flight;
    if (handle->callbacks_in_flight == 0) handle->callback_idle.notify_all();
  }
}
}  // namespace

extern "C" {

EngineHandle* engine_create(void) {
  try {
    return new (std::nothrow) EngineHandle{};
  } catch (...) {
    return nullptr;
  }
}

void engine_set_event_callback(EngineHandle* handle,
                               EngineEventCallback callback,
                               void* user_data) {
  if (handle == nullptr) return;
  std::unique_lock<std::mutex> lock(handle->callback_mutex);
  handle->callback = nullptr;
  handle->callback_user_data = nullptr;
  handle->callback_idle.wait(lock, [handle] {
    return handle->callbacks_in_flight == 0;
  });
  handle->callback_user_data = user_data;
  handle->callback = callback;
}

int32_t engine_post_event(EngineHandle* handle, int32_t code,
                          const char* payload) {
  if (handle == nullptr || payload == nullptr) return 0;
  try {
    const std::string message(payload);
    return handle->scheduler.submit([handle, code, message] {
      deliver_event(handle, code, message);
    }) ? 1 : 0;
  } catch (...) {
    return 0;
  }
}

void engine_free_string(EngineHandle*, const char* payload) {
  delete[] payload;
}

void engine_destroy(EngineHandle* handle) {
  if (handle == nullptr) return;
  engine_set_event_callback(handle, nullptr, nullptr);
  handle->scheduler.stop();
  delete handle;
}

void engine_tick(EngineHandle* handle, double delta_seconds) {
  if (handle == nullptr || !std::isfinite(delta_seconds) || delta_seconds <= 0.0) return;
  double previous = handle->elapsed_seconds.load(std::memory_order_relaxed);
  while (!handle->elapsed_seconds.compare_exchange_weak(
      previous, previous + delta_seconds, std::memory_order_relaxed)) {}
}

double engine_elapsed_seconds(EngineHandle* handle) {
  return handle == nullptr ? 0.0 : handle->elapsed_seconds.load(std::memory_order_relaxed);
}

uint32_t engine_api_version(void) {
  return 1U;
}

}  // extern "C"
