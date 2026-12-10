package com.xuehua.xue_hua_media_compression.job

internal data class ErrorRelayEvent(
    val code: String,
    val message: String,
) : PendingRelayEvent
