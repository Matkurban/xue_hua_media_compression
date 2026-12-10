package com.xuehua.xue_hua_media_compression.video

internal data class EncodedSample(
    val data: ByteArray,
    val pts: Long,
    val flags: Int,
)
