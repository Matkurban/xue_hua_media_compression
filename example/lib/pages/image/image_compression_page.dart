import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:signal_wire/signal_wire.dart';

import '../../controllers/image_compression_controller.dart';
import '../widgets/compression_action_bar.dart';
import '../widgets/compression_result_card.dart';
import '../widgets/error_banner.dart';
import '../widgets/selected_file_banner.dart';
import '../widgets/step_section_card.dart';

class ImageCompressionPage extends WireView<ImageCompressionController> {
  const ImageCompressionPage({super.key});

  static const _maxDimensionPresets = <({String label, int? value})>[
    (label: '不缩放', value: null),
    (label: '2048 px', value: 2048),
    (label: '1280 px', value: 1280),
    (label: '800 px', value: 800),
  ];

  @override
  ImageCompressionController wire() => ImageCompressionController();

  @override
  Widget build(BuildContext context) {
    final controller = controllerOf(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('图片压缩')),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              StepSectionCard(
                stepNumber: 1,
                title: '选择源图片',
                subtitle: '支持 JPEG / PNG / WebP / GIF 等系统可解码格式',
                trailing: SignalBuilder(
                  builder: (context) => FilledButton.tonalIcon(
                    onPressed: controller.isCompressing.value
                        ? null
                        : controller.pickImage,
                    icon: const Icon(Icons.photo_library_outlined, size: 18),
                    label: const Text('选择图片'),
                  ),
                ),
                child: SignalBuilder(
                  builder: (context) => SelectedFileBanner(
                    icon: Icons.image_outlined,
                    emptyText: '尚未选择图片，请点击右上角「选择图片」',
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
                title: '配置压缩参数',
                subtitle: '格式、质量、缩放尺寸与元数据选项',
                child: SignalBuilder(
                  builder: (context) {
                    final busy = controller.isCompressing.value;
                    final formats = controller.availableFormats.value;
                    final currentFormat = controller.format.value;
                    final qualityValue = controller.quality.value;
                    final currentMaxDim = controller.maxDimension.value;
                    final isLossy = controller.isLossyFormat.value;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('目标格式', style: theme.textTheme.labelLarge),
                        const SizedBox(height: 8),
                        if (formats.isEmpty)
                          Text(
                            '当前平台无可用图片输出格式',
                            style: theme.textTheme.bodySmall,
                          )
                        else
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final fmt in formats)
                                ChoiceChip(
                                  label: Text(fmt.name.toUpperCase()),
                                  selected: currentFormat == fmt,
                                  onSelected: busy
                                      ? null
                                      : (_) => controller.setFormat(fmt),
                                ),
                            ],
                          ),
                        if (isLossy) ...[
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Text('压缩质量', style: theme.textTheme.labelLarge),
                              const Spacer(),
                              Text(
                                '${qualityValue.round()}%',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                          Slider(
                            value: qualityValue,
                            min: 1,
                            max: 100,
                            divisions: 99,
                            label: '${qualityValue.round()}',
                            onChanged: busy ? null : controller.setQuality,
                          ),
                        ],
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
                        const SizedBox(height: 6),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('保留 EXIF 元数据'),
                          subtitle: const Text(
                            '默认关闭以保护隐私（Windows/Linux 与 Android HEIC 忽略）',
                          ),
                          value: controller.keepMetadata.value,
                          onChanged: busy ? null : controller.setKeepMetadata,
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
                subtitle: '支持实时进度回调与随时取消',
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
                          startLabel: '开始压缩图片',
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
                  final originalPath = controller.selectedPath.value;
                  final originalSize = controller.selectedSizeBytes.value ?? 0;
                  if (res == null || originalPath == null) {
                    return const SizedBox.shrink();
                  }
                  final outputPath = res.outputPath;
                  return Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: StepSectionCard(
                      stepNumber: 4,
                      title: '压缩结果对比',
                      subtitle: '查看体积变化、分辨率与画面预览',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          CompressionResultCard(
                            fileName: controller.selectedName.value ?? '',
                            originalSizeBytes: originalSize,
                            compressedSizeBytes: res.sizeBytes,
                            width: res.width,
                            height: res.height,
                            outputPath: outputPath,
                            elapsed: controller.elapsed.value,
                            extraMetrics: <({String label, String value})>[
                              (
                                label: '输出格式',
                                value: res.format.name.toUpperCase(),
                              ),
                            ],
                            onOpenOutput: outputPath != null
                                ? controller.openOutputFile
                                : null,
                          ),
                          if (outputPath != null) ...[
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: _ImagePreviewTile(
                                    label: '原图',
                                    path: originalPath,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _ImagePreviewTile(
                                    label: '压缩后',
                                    path: outputPath,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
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

class _ImagePreviewTile extends StatelessWidget {
  const _ImagePreviewTile({required this.label, required this.path});

  final String label;
  final String path;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.file(
            File(path),
            height: 150,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (context, error, stack) => Container(
              height: 150,
              alignment: Alignment.center,
              color: theme.colorScheme.surfaceContainerHighest,
              child: const Text('无法预览该格式'),
            ),
          ),
        ),
      ],
    );
  }
}
