#ifdef NDEBUG
#undef NDEBUG
#endif

#include "aligned_buffer.h"
#include "engine_c_api.h"
#include "engine_scheduler.h"
#include "resource_pipeline.h"

#include <atomic>
#include <cassert>
#include <chrono>
#include <condition_variable>
#include <cstdint>
#include <mutex>
#include <string>
#include <utility>

struct CallbackState {
  EngineHandle* handle{nullptr};
  std::mutex mutex;
  std::condition_variable ready;
  bool received{false};
  int32_t code{0};
  std::string payload;
};

static void on_engine_event(int32_t code, const char* payload, void* user_data) {
  auto* state = static_cast<CallbackState*>(user_data);
  {
    std::lock_guard<std::mutex> lock(state->mutex);
    state->code = code;
    state->payload = payload == nullptr ? "" : payload;
    state->received = true;
  }
  engine_free_string(state->handle, payload);
  state->ready.notify_one();
}

int main() {
  xbox_core::JobScheduler scheduler(2);
  std::atomic<int> completed{0};
  for (int i = 0; i < 32; ++i) {
    assert(scheduler.submit([&completed] { completed.fetch_add(1); }));
  }
  scheduler.wait_idle();
  assert(completed.load() == 32);
  scheduler.stop();
  assert(!scheduler.submit([] {}));

  xbox_core::AlignedBuffer aligned(257, 64);
  assert(aligned.data() != nullptr);
  assert(reinterpret_cast<std::uintptr_t>(aligned.data()) % 64U == 0U);
  xbox_core::AlignedBuffer moved(std::move(aligned));
  assert(moved.size() == 257 && !aligned);

  xbox_core::DoubleBufferedBytes buffers;
  buffers.publish({1, 2, 3});
  const auto first = buffers.snapshot();
  buffers.publish({4, 5});
  const auto second = buffers.snapshot();
  assert(first.size() == 3 && first[0] == 1);
  assert(second.size() == 2 && second[0] == 4);

  EngineHandle* engine = engine_create();
  assert(engine != nullptr);
  assert(engine_api_version() == 1U);
  engine_tick(engine, 1.0 / 60.0);
  engine_tick(engine, -1.0);
  assert(engine_elapsed_seconds(engine) > 0.016 && engine_elapsed_seconds(engine) < 0.017);

  CallbackState state;
  state.handle = engine;
  engine_set_event_callback(engine, on_engine_event, &state);
  assert(engine_post_event(engine, 42, "ready") == 1);
  {
    std::unique_lock<std::mutex> lock(state.mutex);
    const bool delivered = state.ready.wait_for(
        lock, std::chrono::seconds(2), [&state] { return state.received; });
    assert(delivered);
    assert(state.code == 42);
    assert(state.payload == "ready");
  }
  engine_set_event_callback(engine, nullptr, nullptr);
  assert(engine_post_event(engine, 43, "detached") == 1);
  engine_destroy(engine);
  engine_destroy(nullptr);
  return 0;
}
