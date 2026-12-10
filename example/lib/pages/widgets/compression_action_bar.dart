import 'package:material_ui/material_ui.dart';

class CompressionActionBar extends StatelessWidget {
  const CompressionActionBar({
    super.key,
    required this.isCompressing,
    required this.canCompress,
    required this.progress,
    required this.startLabel,
    required this.onStart,
    required this.onCancel,
  });

  final bool isCompressing;
  final bool canCompress;
  final double progress;
  final String startLabel;
  final VoidCallback onStart;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percent = (progress.clamp(0.0, 1.0) * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isCompressing) ...[
          Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: progress <= 0 ? null : progress.clamp(0.0, 1.0),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                progress <= 0 ? '处理中...' : '$percent%',
                style: theme.textTheme.labelMedium,
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: canCompress ? onStart : null,
                icon: const Icon(Icons.compress),
                label: Text(isCompressing ? '压缩中...' : startLabel),
              ),
            ),
            if (isCompressing) ...[
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: onCancel,
                icon: const Icon(Icons.stop_circle_outlined),
                label: const Text('取消'),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
