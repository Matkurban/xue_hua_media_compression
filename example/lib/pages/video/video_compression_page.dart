import 'package:material_ui/material_ui.dart';
import 'package:signal_wire/signal_wire.dart';

import '../../controllers/video_compression_controller.dart';
import '../widgets/compression_action_bar.dart';
import '../widgets/compression_result_card.dart';
import '../widgets/error_banner.dart';
import '../widgets/selected_file_banner.dart';
import '../widgets/step_section_card.dart';

class VideoCompressionPage extends WireView<VideoCompressionController> {
  const VideoCompressionPage({super.key});

  static const _maxDimensionPresets = <({String label, int? value})>[
    (label: '不缩放', value: null),
    (label: '1920 px', value: 1920),
    (label: '1280 px', value: 1280),
    (label: '720 px', value: 720),
  ];

  static const _fpsPresets = <({String label, int? value})>[
    (label: '沿用源帧率', value: null),
    (label: '60 fps', value: 60),
    (label: '30 fps', value: 30),
    (label: '24 fps', value: 24),
  ];

  @override
  VideoCompressionController wire() => VideoCompressionController();

  @override
  Widget build(BuildContext context) {
    final controller = controllerOf(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('视频压缩')),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              StepSectionCard(
                stepNumber: 1,
                title: '选择源视频',
                subtitle: '使用系统原生视频编解码器转码为 MP4',
                trailing: SignalBuilder(
                  builder: (context) => FilledButton.tonalIcon(
                    onPressed: controller.isCompressing.value
                        ? null
                        : controller.pickVideo,
                    icon: const Icon(Icons.video_library_outlined, size: 18),
                    label: const Text('选择视频'),
                  ),
                ),
                child: SignalBuilder(
                  builder: (context) => SelectedFileBanner(
                    icon: Icons.movie_outlined,
                    emptyText: '尚未选择视频，请点击右上角「选择视频」',
                    fileName: controller.selectedName.value,
                    filePath: controller.selectedPath.value,
                    fileSizeBytes: controller.selectedSizeBytes.value,
                    onClear:
                        controller.selectedPath.value != null &&
                            !controller.isCompressing.value
                        ? controller.clearSelection
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              StepSectionCard(
                stepNumber: 2,
                title: '配置编码参数',
                subtitle: '编码格式、目标码率、分辨率、帧率与音轨',
                child: SignalBuilder(
                  builder: (context) {
                    final busy = controller.isCompressing.value;
                    final caps = controller.capabilities.value;
                    final codecs = controller.availableCodecs.value;
                    final currentCodec = controller.codec.value;
                    final bitrate = controller.bitrateMbps.value;
                    final currentMaxDim = controller.maxDimension.value;
                    final currentFps = controller.fps.value;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (caps != null) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerHighest
                                  .withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.developer_board,
                                  size: 18,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    caps.encoderName != null
                                        ? '检测到硬件编码器：${caps.encoderName}'
                                        : '当前无硬件编码器，将使用系统软件编码',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],
                        Text('视频编码', style: theme.textTheme.labelLarge),
                        const SizedBox(height: 8),
                        if (codecs.isEmpty)
                          Text('当前平台无可用视频编码器', style: theme.textTheme.bodySmall)
                        else
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final item in codecs)
                                ChoiceChip(
                                  label: Text(item.name.toUpperCase()),
                                  selected: currentCodec == item,
                                  onSelected: busy
                                      ? null
                                      : (_) => controller.setCodec(item),
                                ),
                            ],
                          ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Text('目标平均码率', style: theme.textTheme.labelLarge),
                            const Spacer(),
                            Text(
                              '${bitrate.toStringAsFixed(1)} Mbps',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                        Slider(
                          value: bitrate,
                          min: 0.5,
                          max: 20,
                          divisions: 39,
                          label: '${bitrate.toStringAsFixed(1)} Mbps',
                          onChanged: busy ? null : controller.setBitrateMbps,
                        ),
                        const SizedBox(height: 10),
                        Text('最长边限制', style: theme.textTheme.labelLarge),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final preset in _maxDimensionPresets)
                              ChoiceChip(
                                label: Text(preset.label),
                                selected: currentMaxDim == preset.value,
                                onSelected: busy
                                    ? null
                                    : (_) => controller.setMaxDimension(
                                        preset.value,
                                      ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text('目标帧率', style: theme.textTheme.labelLarge),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final preset in _fpsPresets)
                              ChoiceChip(
                                label: Text(preset.label),
                                selected: currentFps == preset.value,
                                onSelected: busy
                                    ? null
                                    : (_) => controller.setFps(preset.value),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('保留音轨'),
                          subtitle: const Text('保留或转码为 AAC 音频，关闭则仅输出视频轨'),
                          value: controller.keepAudio.value,
                          onChanged: busy ? null : controller.setKeepAudio,
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              StepSectionCard(
                stepNumber: 3,
                title: '执行压缩',
                subtitle: '后台原生线程转码，支持实时进度与取消',
                child: SignalBuilder(
                  builder: (context) {
                    final error = controller.errorMessage.value;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        CompressionActionBar(
                          isCompressing: controller.isCompressing.value,
                          canCompress: controller.canCompress.value,
                          progress: controller.progress.value,
                          startLabel: '开始压缩视频',
                          onStart: controller.startCompression,
                          onCancel: controller.cancelCompression,
                        ),
                        if (error != null) ...[
                          const SizedBox(height: 12),
                          ErrorBanner(message: error),
                        ],
                      ],
                    );
                  },
                ),
              ),
              SignalBuilder(
                builder: (context) {
                  final res = controller.result.value;
                  if (res == null) {
                    return const SizedBox.shrink();
                  }
                  final originalSize = controller.selectedSizeBytes.value ?? 0;
                  return Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: StepSectionCard(
                      stepNumber: 4,
                      title: '压缩结果',
                      subtitle: '查看体积对比、实际编码器与输出文件',
                      child: CompressionResultCard(
                        fileName: controller.selectedName.value ?? '',
                        originalSizeBytes: originalSize,
                        compressedSizeBytes: res.sizeBytes,
                        width: res.width,
                        height: res.height,
                        outputPath: res.outputPath,
                        elapsed: controller.elapsed.value,
                        extraMetrics: <({String label, String value})>[
                          (label: '输出编码', value: res.codec.name.toUpperCase()),
                          (label: '实际后端', value: res.encoderName),
                        ],
                        onOpenOutput: controller.openOutputFile,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
