cmake_minimum_required(VERSION 3.10)
set(PROJECT_NAME "xue_hua_media_compression")
project(${PROJECT_NAME} LANGUAGES CXX)

set(PLUGIN_NAME "xue_hua_media_compression_plugin")

list(APPEND PLUGIN_SOURCES
  "image/image_vips.cc"
  "image/image_vips.h"
  "job/compression_job.h"
  "messages.g.cc"
  "messages.g.h"
  "video/encoder_spec.h"
  "video/pipeline_run_result.h"
  "video/probe_info.h"
  "video/video_gst.cc"
  "video/video_gst.h"
  "xue_hua_media_compression_linux_plugin.cc"
)

find_package(PkgConfig REQUIRED)
pkg_check_modules(VIPS REQUIRED IMPORTED_TARGET vips)
pkg_check_modules(GST REQUIRED IMPORTED_TARGET
  gstreamer-1.0 gstreamer-pbutils-1.0 gstreamer-video-1.0)

add_library(${PLUGIN_NAME} SHARED
  ${PLUGIN_SOURCES}
)

apply_standard_settings(${PLUGIN_NAME})
set_target_properties(${PLUGIN_NAME} PROPERTIES
  CXX_VISIBILITY_PRESET hidden
  CXX_STANDARD 17)
target_compile_definitions(${PLUGIN_NAME} PRIVATE FLUTTER_PLUGIN_IMPL)
target_include_directories(${PLUGIN_NAME} PRIVATE
  "${CMAKE_CURRENT_SOURCE_DIR}")
target_include_directories(${PLUGIN_NAME} INTERFACE
  "${CMAKE_CURRENT_SOURCE_DIR}/include")
target_link_libraries(${PLUGIN_NAME} PRIVATE flutter)
target_link_libraries(${PLUGIN_NAME} PRIVATE PkgConfig::GTK)
target_link_libraries(${PLUGIN_NAME} PRIVATE PkgConfig::VIPS)
target_link_libraries(${PLUGIN_NAME} PRIVATE PkgConfig::GST)

set(xue_hua_media_compression_bundled_libraries
  ""
  PARENT_SCOPE
)
