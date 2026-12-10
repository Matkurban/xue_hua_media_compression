package com.xuehua.xue_hua_media_compression.job

internal class CompressionJob {
    @Volatile
    var cancelled = false

    private val gate = Any()
    private var started = false
    private var workerFinished = false
    private var disposeRequested = false
    private var relay: JobFlutterEventRelay? = null

    fun begin(eventRelay: JobFlutterEventRelay): Boolean {
        synchronized(gate) {
            if (started || disposeRequested) {
                return false
            }
            started = true
            relay = eventRelay
            return true
        }
    }

    fun onWorkerFinished() {
        val relayToDispose =
            synchronized(gate) {
                workerFinished = true
                if (disposeRequested) relay else null
            }
        relayToDispose?.dispose()
    }

    fun requestDispose() {
        cancelled = true
        val relayToDispose =
            synchronized(gate) {
                disposeRequested = true
                if (!started || workerFinished) relay else null
            }
        relayToDispose?.dispose()
    }
}
