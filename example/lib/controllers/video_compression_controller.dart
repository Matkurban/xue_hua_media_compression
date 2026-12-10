import 'dart:async';
import 'dart:io';

import 'package:signal_wire/signal_wire.dart';
import 'package:xue_hua_file_operations/xue_hua_file_operations.dart';
import 'package:xue_hua_media_compression/xue_hua_media_compression.dart';

import '../utils/format_utils.dart';

class VideoCompressionController extends WireController {
  late final capabilities = createSignal<VideoCompressionCapabilities?>(null);
  late final loadingCapabilities = createSignal<bool>(true);

  late final selectedPath = createSignal<String?>(null);
  late final selectedName = createSignal<String?>(null);
  late final selectedSizeBytes = createSignal<int?>(null);

  late final codec = createSignal<VideoCodec>(VideoCodec.h264);
  late final bitrateMbps = createSignal<double>(2.0);
  late final maxDimension = createSignal<int?>(null);
  late final fps = createSignal<int?>(null);
  late final keepAudio = createSignal<bool>(true);

  late final isCompressing = createSignal<bool>(false);
  late final progress = createSignal<double>(0);

  late final result = createSignal<VideoCompressResult?>(null);
  late final elapsed = createSignal<Duration?>(null);
  late final errorMessage = createSignal<String?>(null);

  late final availableCodecs = createComputed<List<VideoCodec>>(() {
    final caps = capabilities.value;
    if (caps == null) {
      return const <VideoCodec>[VideoCodec.h264];
    }
    return caps.codecs.toList(growable: false);
  });

  late final canCompress = createComputed<bool>(
    () =>
        selectedPath.value != null &&
        !isCompressing.value &&
        availableCodecs.value.isNotEmpty,
  );

  CompressionSession<VideoCompressResult>? _session;
  StreamSubscription<double>? _progressSub;
  bool _closed = false;

  @override
  void onInit() {
    super.onInit();
    unawaited(loadCapabilities());
  }

  Future<void> loadCapabilities() async {
    loadingCapabilities.value = true;
    try {
      final caps = await XueHuaMediaCompression.video.queryCapabilities();
      if (_closed) return;
      capabilities.value = caps;
      if (caps.codecs.isNotEmpty && !caps.codecs.contains(codec.value)) {
        codec.value = caps.codecs.first;
      }
    } catch (error) {
      if (!_closed) {
        errorMessage.value = '查询视频能力失败：$error';
      }
    } finally {
      if (!_closed) {
        loadingCapabilities.value = false;
      }
    }
  }

  Future<void> pickVideo() async {
    if (isCompressing.value) return;
    errorMessage.value = null;
    try {
      final picked = await XueHuaFileOperations.instance.pickFile(
        type: FileType.video,
        dialogTitle: '选择要压缩的视频',
      );
      if (_closed || picked == null) return;
      final path = picked.path;
      if (path == null || path.isEmpty) {
        errorMessage.value = '所选文件缺少本地路径，无法压缩。';
        return;
      }
      var size = picked.size;
      if (size <= 0) {
        try {
          size = await File(path).length();
        } catch (_) {}
      }
      selectedPath.value = path;
      selectedName.value = picked.name;
      selectedSizeBytes.value = size;
      result.value = null;
      elapsed.value = null;
      progress.value = 0;
    } on FileOperationsException catch (error) {
      if (!_closed) {
        errorMessage.value = '选择视频失败：${error.message}';
      }
    } catch (error) {
      if (!_closed) {
        errorMessage.value = '选择视频失败：$error';
      }
    }
  }

  void clearSelection() {
    if (isCompressing.value) return;
    selectedPath.value = null;
    selectedName.value = null;
    selectedSizeBytes.value = null;
    result.value = null;
    elapsed.value = null;
    errorMessage.value = null;
    progress.value = 0;
  }

  void setCodec(VideoCodec value) {
    if (isCompressing.value) return;
    codec.value = value;
  }

  void setBitrateMbps(double value) {
    if (isCompressing.value) return;
    bitrateMbps.value = value;
  }

  void setMaxDimension(int? value) {
    if (isCompressing.value) return;
    maxDimension.value = value;
  }

  void setFps(int? value) {
    if (isCompressing.value) return;
    fps.value = value;
  }

  void setKeepAudio(bool value) {
    if (isCompressing.value) return;
    keepAudio.value = value;
  }

  Future<void> startCompression() async {
    final inputPath = selectedPath.value;
    if (inputPath == null || isCompressing.value) return;

    isCompressing.value = true;
    errorMessage.value = null;
    result.value = null;
    elapsed.value = null;
    progress.value = 0;

    CompressionSession<VideoCompressResult>? session;
    StreamSubscription<double>? sub;

    try {
      final outputPath = buildTempOutputPath('xh_vid_out', '.mp4');
      session = XueHuaMediaCompression.video.compress(
        inputPath: inputPath,
        outputPath: outputPath,
        options: VideoCompressOptions(
          codec: codec.value,
          bitrate: (bitrateMbps.value * 1000000).round(),
          fps: fps.value,
          maxDimension: maxDimension.value,
          keepAudio: keepAudio.value,
        ),
      );
      _session = session;
      sub = session.progress.listen((double value) {
        if (!_closed) {
          progress.value = value;
        }
      });
      _progressSub = sub;

      final stopwatch = Stopwatch()..start();
      final compressResult = await session.result;
      stopwatch.stop();
      if (_closed) return;

      result.value = compressResult;
      elapsed.value = stopwatch.elapsed;
      progress.value = 1;
    } on MediaCompressionException catch (error) {
      if (_closed) return;
      if (error.code == MediaCompressionException.cancelled) {
        errorMessage.value = '已取消压缩';
      } else {
        errorMessage.value = '$error';
      }
    } catch (error) {
      if (!_closed) {
        errorMessage.value = '$error';
      }
    } finally {
      if (identical(_progressSub, sub)) {
        _progressSub = null;
      }
      await sub?.cancel();
      if (identical(_session, session)) {
        _session = null;
      }
      await session?.dispose();
      if (!_closed) {
        isCompressing.value = false;
      }
    }
  }

  Future<void> cancelCompression() async {
    await _session?.cancel();
  }

  Future<void> openOutputFile() async {
    final path = result.value?.outputPath;
    if (path == null || path.isEmpty) return;
    try {
      await XueHuaFileOperations.instance.openFile(path: path);
    } on FileOperationsException catch (error) {
      if (!_closed) {
        errorMessage.value = '打开输出文件失败：${error.message}';
      }
    } catch (error) {
      if (!_closed) {
        errorMessage.value = '打开输出文件失败：$error';
      }
    }
  }

  @override
  void onClose() {
    _closed = true;
    final sub = _progressSub;
    _progressSub = null;
    if (sub != null) {
      unawaited(sub.cancel());
    }
    final session = _session;
    _session = null;
    if (session != null) {
      unawaited(session.cancel().whenComplete(session.dispose));
    }
    super.onClose();
  }
}
