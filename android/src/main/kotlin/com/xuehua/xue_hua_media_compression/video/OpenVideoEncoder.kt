package com.xuehua.xue_hua_media_compression.video

import android.media.MediaCodec
import android.media.MediaFormat

internal class OpenVideoEncoder(
    val codec: MediaCodec,
    val hardware: Boolean,
    val colorFormat: Int,
    val width: Int,
    val height: Int,
    var format: MediaFormat? = null,
)
