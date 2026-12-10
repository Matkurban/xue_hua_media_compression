#ifndef XUE_HUA_MEDIA_COMPRESSION_LINUX_JOB_COMPRESSION_JOB_H_
#define XUE_HUA_MEDIA_COMPRESSION_LINUX_JOB_COMPRESSION_JOB_H_

#include <glib-object.h>

#include <atomic>
#include <cstdint>
#include <optional>

#include "messages.g.h"

struct CompressionJob {
  int64_t id = 0;
  XhMcMediaCompressionFlutterApi* flutter_api = nullptr;
  std::atomic<bool> cancelled{false};
  bool started = false;
  bool closed = false;
  bool terminal = false;
  bool sent_positive = false;
  int64_t last_progress_sent_us = 0;
  std::optional<double> last_progress;

  ~CompressionJob() {
    if (flutter_api != nullptr) {
      g_object_unref(flutter_api);
      flutter_api = nullptr;
    }
  }
};

#endif  // XUE_HUA_MEDIA_COMPRESSION_LINUX_JOB_COMPRESSION_JOB_H_
