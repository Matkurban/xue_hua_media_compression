package com.xuehua.xue_hua_media_compression.job

import com.xuehua.xue_hua_media_compression.VideoCompressResultMsg

internal data class VideoCompletedRelayEvent(
    val result: VideoCompressResultMsg,
) : PendingRelayEvent
