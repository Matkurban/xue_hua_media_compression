#ifndef XUE_HUA_MEDIA_COMPRESSION_LINUX_VIDEO_ENCODER_SPEC_H_
#define XUE_HUA_MEDIA_COMPRESSION_LINUX_VIDEO_ENCODER_SPEC_H_

// Encoders in priority order: hardware first, software fallback last.
struct EncoderSpec {
  const char* factory;
  bool hardware;
  // Property names; nullptr when the element has no equivalent.
  const char* bitrate_prop;
  bool bitrate_in_kbps;
  const char* gop_prop;
};

#endif  // XUE_HUA_MEDIA_COMPRESSION_LINUX_VIDEO_ENCODER_SPEC_H_
