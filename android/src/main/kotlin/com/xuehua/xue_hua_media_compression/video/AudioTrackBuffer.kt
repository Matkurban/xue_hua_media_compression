package com.xuehua.xue_hua_media_compression.video

import android.media.MediaFormat

internal data class AudioTrackBuffer(
    val format: MediaFormat,
    val samples: List<EncodedSample>,
)
