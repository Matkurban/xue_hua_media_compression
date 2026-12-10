#ifndef XUE_HUA_MEDIA_COMPRESSION_WINDOWS_IMAGE_WIC_ERROR_H_
#define XUE_HUA_MEDIA_COMPRESSION_WINDOWS_IMAGE_WIC_ERROR_H_

#include <stdexcept>
#include <string>
#include <utility>

namespace xue_hua_media_compression {

class WicError : public std::runtime_error {
 public:
  WicError(std::string code, const std::string& message)
      : std::runtime_error(message), code_(std::move(code)) {}
  const std::string& code() const { return code_; }

 private:
  std::string code_;
};

}  // namespace xue_hua_media_compression

#endif  // XUE_HUA_MEDIA_COMPRESSION_WINDOWS_IMAGE_WIC_ERROR_H_
