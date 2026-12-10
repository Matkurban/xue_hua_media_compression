import 'package:material_ui/material_ui.dart';

import '../../utils/format_utils.dart';

class SelectedFileBanner extends StatelessWidget {
  const SelectedFileBanner({
    super.key,
    required this.icon,
    required this.emptyText,
    this.fileName,
    this.filePath,
    this.fileSizeBytes,
    this.onClear,
  });

  final IconData icon;
  final String emptyText;
  final String? fileName;
  final String? filePath;
  final int? fileSizeBytes;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hasFile = filePath != null && filePath!.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: hasFile
            ? colors.secondaryContainer.withValues(alpha: 0.45)
            : colors.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: hasFile
          ? Row(
              children: [
                Icon(icon, color: colors.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fileName ?? filePath!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        fileSizeBytes != null && fileSizeBytes! > 0
                            ? '原始大小：${formatBytes(fileSizeBytes!)}'
                            : filePath!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (onClear != null)
                  IconButton(
                    tooltip: '清除已选文件',
                    onPressed: onClear,
                    icon: const Icon(Icons.close, size: 18),
                  ),
              ],
            )
          : Row(
              children: [
                Icon(icon, color: colors.onSurfaceVariant),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    emptyText,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
