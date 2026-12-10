cmake_minimum_required(VERSION 3.14)
set(PROJECT_NAME "xue_hua_media_compression")
project(${PROJECT_NAME} LANGUAGES CXX)

cmake_policy(VERSION 3.14...3.25)

# Flutter generated_plugins.cmake links ${plugin}_plugin. Keep that name as an
# ALIAS so MSBuild IntDir / .tlog paths can use a short real target (MAX_PATH).
set(PLUGIN_NAME "xue_hua_media_compression_plugin")
set(PLUGIN_TARGET "xhmc_win")

# Keep object-file paths under Win32 MAX_PATH (260) on deep checkouts.
set(CMAKE_OBJECT_PATH_MAX 200)

list(APPEND PLUGIN_SOURCES
  "image/image_wic.cpp"
  "image/image_wic.h"
  "image/wic_error.h"
  "job/compression_job.h"
  "job/main_thread_dispatcher.h"
  "messages.g.cpp"
  "messages.g.h"
  "video/audio_info.h"
  "video/frame_info.h"
  "video/pixel_layout.h"
  "video/transcode_failure.h"
  "video/video_transcoder.cpp"
  "video/video_transcoder.h"
  "xue_hua_media_compression_windows_plugin.cpp"
  "xue_hua_media_compression_windows_plugin.h"
)

add_library(${PLUGIN_TARGET} SHARED
  "include/xue_hua_media_compression/xue_hua_media_compression_windows_plugin_c_api.h"
  "xue_hua_media_compression_windows_plugin_c_api.cpp"
  ${PLUGIN_SOURCES}
)

apply_standard_settings(${PLUGIN_TARGET})

if(MSVC)
  target_compile_options(${PLUGIN_TARGET} PRIVATE "/utf-8")
endif()
target_compile_definitions(${PLUGIN_TARGET} PRIVATE NOMINMAX)

# Resolve the plugin-symlink to the real package path so /I stays under MAX_PATH.
get_filename_component(PLUGIN_SRC_DIR "${CMAKE_CURRENT_SOURCE_DIR}" REALPATH)

set_target_properties(${PLUGIN_TARGET} PROPERTIES
  CXX_VISIBILITY_PRESET hidden
  CXX_STANDARD 17
  OUTPUT_NAME ${PLUGIN_NAME})
target_compile_definitions(${PLUGIN_TARGET} PRIVATE FLUTTER_PLUGIN_IMPL)
target_include_directories(${PLUGIN_TARGET} PRIVATE
  "${PLUGIN_SRC_DIR}"
  "${PLUGIN_SRC_DIR}/include")
target_include_directories(${PLUGIN_TARGET} INTERFACE
  "${PLUGIN_SRC_DIR}/include")
target_link_libraries(${PLUGIN_TARGET} PRIVATE flutter flutter_wrapper_plugin)
# Media Foundation only. Do not link FFmpeg, libav*, or gst-libav.
target_link_libraries(${PLUGIN_TARGET} PRIVATE
  windowscodecs ole32 oleaut32 mfplat mfreadwrite mfuuid wmcodecdspuuid)

add_library(${PLUGIN_NAME} ALIAS ${PLUGIN_TARGET})

set(xue_hua_media_compression_bundled_libraries
  ""
  PARENT_SCOPE
)
