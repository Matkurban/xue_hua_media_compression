#ifndef XUE_HUA_MEDIA_COMPRESSION_WINDOWS_VIDEO_AUDIO_INFO_H_
#define XUE_HUA_MEDIA_COMPRESSION_WINDOWS_VIDEO_AUDIO_INFO_H_

#include <windows.h>

namespace xue_hua_media_compression {

struct AudioInfo {
  bool present = false;
  UINT32 rate = 48000;
  UINT32 channels = 2;
  UINT32 bits = 16;
};

}  // namespace xue_hua_media_compression

#endif  // XUE_HUA_MEDIA_COMPRESSION_WINDOWS_VIDEO_AUDIO_INFO_H_
