#ifndef XUE_HUA_MEDIA_COMPRESSION_WINDOWS_VIDEO_TRANSCODE_FAILURE_H_
#define XUE_HUA_MEDIA_COMPRESSION_WINDOWS_VIDEO_TRANSCODE_FAILURE_H_

#include <string>

namespace xue_hua_media_compression {

struct TranscodeFailure {
  std::string code;
  std::string message;
};

}  // namespace xue_hua_media_compression

#endif  // XUE_HUA_MEDIA_COMPRESSION_WINDOWS_VIDEO_TRANSCODE_FAILURE_H_
