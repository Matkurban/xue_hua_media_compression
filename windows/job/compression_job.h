#ifndef XUE_HUA_MEDIA_COMPRESSION_WINDOWS_JOB_COMPRESSION_JOB_H_
#define XUE_HUA_MEDIA_COMPRESSION_WINDOWS_JOB_COMPRESSION_JOB_H_

#include <atomic>
#include <cstdint>
#include <memory>
#include <optional>
#include <string>

#include "messages.g.h"

namespace xue_hua_media_compression {

struct CompressionJob {
  std::unique_ptr<MediaCompressionFlutterApi> flutter_api;
  std::shared_ptr<std::atomic<bool>> cancelled =
      std::make_shared<std::atomic<bool>>(false);
  std::atomic<bool> output_opened{false};
  std::string output_path;
  bool started = false;
  bool closed = false;
  bool terminal = false;
  bool sent_positive = false;
  uint64_t last_progress_sent_ms = 0;
  std::optional<double> last_progress;
};

}  // namespace xue_hua_media_compression

#endif  // XUE_HUA_MEDIA_COMPRESSION_WINDOWS_JOB_COMPRESSION_JOB_H_
