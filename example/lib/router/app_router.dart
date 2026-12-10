import 'package:xue_hua_adaptive_sliding_layout/xue_hua_adaptive_sliding_layout.dart';

import '../pages/capabilities/capabilities_page.dart';
import '../pages/image/image_compression_page.dart';
import '../pages/video/video_compression_page.dart';
import '../shell/app_shell.dart';

AdaptiveRouter createAppRouter() {
  return AdaptiveRouter(
    initialLocation: '/image',
    routes: [
      AdaptiveShellRoute(
        builder: (context, shell, child) =>
            AppShell(shell: shell, child: child),
        branches: [
          AdaptiveBranch(
            routes: [
              AdaptiveRoute(
                path: '/image',
                title: (_) => '图片压缩',
                builder: (context, state) => const ImageCompressionPage(),
              ),
            ],
          ),
          AdaptiveBranch(
            routes: [
              AdaptiveRoute(
                path: '/video',
                title: (_) => '视频压缩',
                builder: (context, state) => const VideoCompressionPage(),
              ),
            ],
          ),
          AdaptiveBranch(
            routes: [
              AdaptiveRoute(
                path: '/capabilities',
                title: (_) => '平台能力',
                builder: (context, state) => const CapabilitiesPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
