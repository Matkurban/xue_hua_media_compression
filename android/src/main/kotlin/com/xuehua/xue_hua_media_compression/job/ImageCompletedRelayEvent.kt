package com.xuehua.xue_hua_media_compression.job

import com.xuehua.xue_hua_media_compression.ImageCompressResultMsg

internal data class ImageCompletedRelayEvent(
    val result: ImageCompressResultMsg,
) : PendingRelayEvent
