#ifndef XUE_HUA_MEDIA_COMPRESSION_LINUX_VIDEO_PROBE_INFO_H_
#define XUE_HUA_MEDIA_COMPRESSION_LINUX_VIDEO_PROBE_INFO_H_

#include <gst/gst.h>

struct ProbeInfo {
  int width = 0;
  int height = 0;
  bool has_audio = false;
  GstClockTime duration = GST_CLOCK_TIME_NONE;
};

#endif  // XUE_HUA_MEDIA_COMPRESSION_LINUX_VIDEO_PROBE_INFO_H_
