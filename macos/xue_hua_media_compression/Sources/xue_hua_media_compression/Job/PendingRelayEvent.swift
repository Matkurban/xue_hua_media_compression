import Foundation

enum PendingRelayEvent {
  case progress(Double)
  case imageCompleted(ImageCompressResultMsg)
  case videoCompleted(VideoCompressResultMsg)
  case error(String, String)
}
