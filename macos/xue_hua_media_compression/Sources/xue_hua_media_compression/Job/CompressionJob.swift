import Foundation

final class CompressionJob: @unchecked Sendable {
  let id: Int64
  private let lock = NSLock()
  private var started = false
  private var cancelled = false
  private var finished = false
  private var relay: JobFlutterEventRelay?
  private var video: VideoCompressor?

  init(id: Int64) {
    self.id = id
  }

  func begin(relay: JobFlutterEventRelay) -> Bool {
    lock.lock()
    defer { lock.unlock() }
    guard !started, !finished else {
      return false
    }
    started = true
    self.relay = relay
    return true
  }

  func attach(video: VideoCompressor) {
    lock.lock()
    let alreadyCancelled = cancelled
    self.video = video
    lock.unlock()
    if alreadyCancelled {
      video.cancel()
    }
  }

  func isCancelled() -> Bool {
    lock.lock()
    defer { lock.unlock() }
    return cancelled
  }

  func cancel() {
    lock.lock()
    if finished {
      lock.unlock()
      return
    }
    cancelled = true
    let activeVideo = video
    lock.unlock()
    activeVideo?.cancel()
  }

  func markFinished() {
    lock.lock()
    finished = true
    video = nil
    lock.unlock()
  }

  func dispose() {
    cancel()
    lock.lock()
    let activeRelay = relay
    relay = nil
    finished = true
    lock.unlock()
    activeRelay?.dispose()
  }
}
