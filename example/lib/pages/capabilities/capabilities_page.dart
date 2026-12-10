import 'package:material_ui/material_ui.dart';
import 'package:signal_wire/signal_wire.dart';

import '../../controllers/capabilities_controller.dart';
import '../widgets/error_banner.dart';

class CapabilitiesPage extends WireView<CapabilitiesController> {
  const CapabilitiesPage({super.key});

  @override
  CapabilitiesController wire() => CapabilitiesController();

  @override
  Widget build(BuildContext context) {
    final controller = controllerOf(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('平台能力'),
        actions: [
          SignalBuilder(
            builder: (context) => IconButton(
              tooltip: '重新检测',
              onPressed: controller.isLoading.value ? null : controller.refresh,
              icon: const Icon(Icons.refresh),
            ),
          ),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: SignalBuilder(
            builder: (context) {
              final loading = controller.isLoading.value;
              final error = controller.errorMessage.value;
              final imageCaps = controller.imageCapabilities.value;
              final videoCaps = controller.videoCapabilities.value;

              if (loading && imageCaps == null && videoCaps == null) {
                return const Center(child: CircularProgressIndicator());
              }

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (error != null) ...[
                    ErrorBanner(message: error),
                    const SizedBox(height: 12),
                  ],
                  _CapabilityCard(
                    icon: Icons.image_outlined,
                    title: '图片编解码能力',
                    child: imageCaps == null
                        ? Text('暂无数据', style: theme.textTheme.bodyMedium)
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _TagGroup(
                                label: '支持解码的输入格式',
                                tags: imageCaps.inputFormats
                                    .map((f) => f.name.toUpperCase())
                                    .toList(growable: false),
                              ),
                              const SizedBox(height: 14),
                              _TagGroup(
                                label: '支持编码的输出格式',
                                tags: imageCaps.outputFormats
                                    .map((f) => f.name.toUpperCase())
                                    .toList(growable: false),
                              ),
                            ],
                          ),
                  ),
                  const SizedBox(height: 12),
                  _CapabilityCard(
                    icon: Icons.movie_outlined,
                    title: '视频编码能力',
                    child: videoCaps == null
                        ? Text('暂无数据', style: theme.textTheme.bodyMedium)
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _CapabilityKeyValue(
                                label: '硬件编码器',
                                value: videoCaps.encoderName ?? '无（仅软编或未检测到）',
                              ),
                              _CapabilityKeyValue(
                                label: 'Android content:// 支持',
                                value: videoCaps.acceptsContentUri
                                    ? '支持'
                                    : '不支持',
                              ),
                              const SizedBox(height: 12),
                              _TagGroup(
                                label: '可用视频编码',
                                tags: videoCaps.codecs
                                    .map((c) => c.name.toUpperCase())
                                    .toList(growable: false),
                              ),
                            ],
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CapabilityCard extends StatelessWidget {
  const _CapabilityCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      elevation: 0,
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, color: colors.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            child,
          ],
        ),
      ),
    );
  }
}

class _TagGroup extends StatelessWidget {
  const _TagGroup({required this.label, required this.tags});

  final String label;
  final List<String> tags;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        if (tags.isEmpty)
          Text('无', style: theme.textTheme.bodyMedium)
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tag in tags)
                Chip(label: Text(tag), visualDensity: VisualDensity.compact),
            ],
          ),
      ],
    );
  }
}

class _CapabilityKeyValue extends StatelessWidget {
  const _CapabilityKeyValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 170,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
