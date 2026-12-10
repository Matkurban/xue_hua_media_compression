import 'package:material_ui/material_ui.dart';

import '../../utils/format_utils.dart';

class CompressionResultCard extends StatelessWidget {
  const CompressionResultCard({
    super.key,
    required this.fileName,
    required this.originalSizeBytes,
    required this.compressedSizeBytes,
    required this.width,
    required this.height,
    required this.outputPath,
    this.elapsed,
    this.extraMetrics = const <({String label, String value})>[],
    this.onOpenOutput,
  });

  final String fileName;
  final int originalSizeBytes;
  final int compressedSizeBytes;
  final int width;
  final int height;
  final String? outputPath;
  final Duration? elapsed;
  final List<({String label, String value})> extraMetrics;
  final VoidCallback? onOpenOutput;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isSmaller = compressedSizeBytes <= originalSizeBytes;
    final deltaColor = isSmaller
        ? Colors.green.shade700
        : Colors.orange.shade800;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _MetricRow(label: '源文件名', value: fileName),
          _MetricRow(label: '原始大小', value: formatBytes(originalSizeBytes)),
          _MetricRow(label: '压缩后大小', value: formatBytes(compressedSizeBytes)),
          _MetricRow(
            label: '体积变化',
            value: formatCompressionDelta(
              originalSizeBytes,
              compressedSizeBytes,
            ),
            valueColor: deltaColor,
          ),
          _MetricRow(label: '输出分辨率', value: '$width × $height'),
          if (elapsed != null)
            _MetricRow(label: '压缩耗时', value: formatDurationMs(elapsed!)),
          for (final item in extraMetrics)
            _MetricRow(label: item.label, value: item.value),
          if (outputPath != null && outputPath!.isNotEmpty) ...[
            _MetricRow(label: '输出路径', value: outputPath!),
            if (onOpenOutput != null) ...[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.tonalIcon(
                  onPressed: onOpenOutput,
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: const Text('打开输出文件'),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 88,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: valueColor,
                fontWeight: valueColor != null
                    ? FontWeight.w600
                    : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
