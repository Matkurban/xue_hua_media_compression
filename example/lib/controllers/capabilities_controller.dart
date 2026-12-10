import 'dart:async';

import 'package:signal_wire/signal_wire.dart';
import 'package:xue_hua_media_compression/xue_hua_media_compression.dart';

class CapabilitiesController extends WireController {
  late final imageCapabilities = createSignal<ImageCompressionCapabilities?>(
    null,
  );
  late final videoCapabilities = createSignal<VideoCompressionCapabilities?>(
    null,
  );
  late final isLoading = createSignal<bool>(true);
  late final errorMessage = createSignal<String?>(null);

  bool _closed = false;

  @override
  void onInit() {
    super.onInit();
    unawaited(refresh());
  }

  Future<void> refresh() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final imageCaps = await XueHuaMediaCompression.image.queryCapabilities();
      final videoCaps = await XueHuaMediaCompression.video.queryCapabilities();
      if (_closed) return;
      imageCapabilities.value = imageCaps;
      videoCapabilities.value = videoCaps;
    } catch (error) {
      if (!_closed) {
        errorMessage.value = '查询平台能力失败：$error';
      }
    } finally {
      if (!_closed) {
        isLoading.value = false;
      }
    }
  }

  @override
  void onClose() {
    _closed = true;
    super.onClose();
  }
}
