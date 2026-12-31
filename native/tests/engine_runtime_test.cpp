#include "engine_c_api.h"
#include "engine_scheduler.h"
#include "resource_pipeline.h"

#include <atomic>
#include <cassert>
#include <cstdint>
#include <vector>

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
  engine_destroy(engine);
  engine_destroy(nullptr);
  return 0;
}
