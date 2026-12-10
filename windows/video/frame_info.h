#ifndef XUE_HUA_MEDIA_COMPRESSION_WINDOWS_VIDEO_FRAME_INFO_H_
#define XUE_HUA_MEDIA_COMPRESSION_WINDOWS_VIDEO_FRAME_INFO_H_

#include <windows.h>

#include "video/pixel_layout.h"

namespace xue_hua_media_compression {

struct FrameInfo {
  UINT width = 0;
  UINT height = 0;
  UINT fps_num = 30;
  UINT fps_den = 1;
  LONGLONG duration = 0;
  PixelLayout layout = PixelLayout::kRgb32;
  LONG stride = 0;
};

}  // namespace xue_hua_media_compression

#endif  // XUE_HUA_MEDIA_COMPRESSION_WINDOWS_VIDEO_FRAME_INFO_H_
