#pragma once

#include <condition_variable>
#include <cstddef>
#include <functional>
#include <mutex>
#include <queue>
#include <thread>
#include <vector>

namespace xbox_core {

// A small draining worker pool for CPU-side engine jobs.
class JobScheduler final {
 public:
  explicit JobScheduler(std::size_t worker_count = 0);
  ~JobScheduler();

  JobScheduler(const JobScheduler&) = delete;
  JobScheduler& operator=(const JobScheduler&) = delete;

  // Returns false once shutdown has started.
  bool submit(std::function<void()> job);
  void wait_idle();
  void stop();
  std::size_t worker_count() const noexcept;

 private:
  void worker_loop();

  mutable std::mutex mutex_;
  std::condition_variable work_ready_;
  std::condition_variable idle_;
  std::queue<std::function<void()>> jobs_;
  std::vector<std::thread> workers_;
  std::size_t active_jobs_{0};
  bool stopping_{false};
};

}  // namespace xbox_core
