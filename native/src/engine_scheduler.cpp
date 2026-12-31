#include "engine_scheduler.h"

#include <algorithm>
#include <exception>

namespace xbox_core {

JobScheduler::JobScheduler(std::size_t worker_count) {
  if (worker_count == 0) {
    worker_count = std::min<std::size_t>(4, std::max<std::size_t>(1, std::thread::hardware_concurrency()));
  }
  workers_.reserve(worker_count);
  for (std::size_t i = 0; i < worker_count; ++i) {
    workers_.emplace_back([this] { worker_loop(); });
  }
}

JobScheduler::~JobScheduler() {
  stop();
}

bool JobScheduler::submit(std::function<void()> job) {
  if (!job) return false;
  {
    std::lock_guard<std::mutex> lock(mutex_);
    if (stopping_) return false;
    jobs_.push(std::move(job));
  }
  work_ready_.notify_one();
  return true;
}

void JobScheduler::wait_idle() {
  std::unique_lock<std::mutex> lock(mutex_);
  idle_.wait(lock, [this] { return jobs_.empty() && active_jobs_ == 0; });
}

void JobScheduler::stop() {
  {
    std::lock_guard<std::mutex> lock(mutex_);
    if (stopping_) {
      // Another caller may have initiated shutdown; joining remains serialized
      // by the lifecycle owner, which is the destructor/engine owner.
    } else {
      stopping_ = true;
    }
  }
  work_ready_.notify_all();
  for (auto& worker : workers_) {
    if (worker.joinable()) worker.join();
  }
  workers_.clear();
}

std::size_t JobScheduler::worker_count() const noexcept {
  return workers_.size();
}

void JobScheduler::worker_loop() {
  for (;;) {
    std::function<void()> job;
    {
      std::unique_lock<std::mutex> lock(mutex_);
      work_ready_.wait(lock, [this] { return stopping_ || !jobs_.empty(); });
      if (stopping_ && jobs_.empty()) return;
      job = std::move(jobs_.front());
      jobs_.pop();
      ++active_jobs_;
    }

    try {
      job();
    } catch (...) {
      // A failed job must not terminate a worker or strand the idle condition.
    }

    {
      std::lock_guard<std::mutex> lock(mutex_);
      --active_jobs_;
      if (jobs_.empty() && active_jobs_ == 0) idle_.notify_all();
    }
  }
}

}  // namespace xbox_core
