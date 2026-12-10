import 'dart:io';

import 'package:xue_hua_media_compression/xue_hua_media_compression.dart';

String formatBytes(int bytes) {
  if (bytes <= 0) return '0 B';
  const units = <String>['B', 'KB', 'MB', 'GB'];
  var size = bytes.toDouble();
  var unit = 0;
  while (size >= 1024 && unit < units.length - 1) {
    size /= 1024;
    unit++;
  }
  return '${size.toStringAsFixed(unit == 0 ? 0 : 2)} ${units[unit]}';
}

String formatCompressionDelta(int originalBytes, int compressedBytes) {
  final saved = originalBytes - compressedBytes;
  final ratio = originalBytes <= 0 ? 0.0 : (saved / originalBytes) * 100;
  final prefix = saved >= 0 ? '节省 ' : '增加 ';
  return '$prefix${formatBytes(saved.abs())} (${ratio.abs().toStringAsFixed(1)}%)';
}

String formatDurationMs(Duration duration) {
  if (duration.inMilliseconds < 1000) {
    return '${duration.inMilliseconds} ms';
  }
  return '${(duration.inMilliseconds / 1000).toStringAsFixed(2)} s';
}

String imageFormatExtension(ImageFormat format) {
  return switch (format) {
    ImageFormat.jpeg => '.jpg',
    ImageFormat.png => '.png',
    ImageFormat.webp => '.webp',
    ImageFormat.gif => '.gif',
    ImageFormat.avif => '.avif',
    ImageFormat.heic => '.heic',
  };
}

String buildTempOutputPath(String prefix, String extension) {
  final sep = Platform.pathSeparator;
  final base = Directory.systemTemp.path;
  final normalizedBase = base.endsWith(sep)
      ? base.substring(0, base.length - 1)
      : base;
  return '$normalizedBase$sep${prefix}_${DateTime.now().millisecondsSinceEpoch}$extension';
}
