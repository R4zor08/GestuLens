import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/platform_capabilities.dart';
import '../../core/services/app_state.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/explore_grid_tile.dart';
import '../../core/widgets/gestulens_logo.dart';
import '../../core/widgets/gl_button.dart';
import '../../core/widgets/gl_card.dart';
import '../../core/widgets/model_status_banner.dart';
import '../history/history_screen.dart';
import '../image_recognition/image_recognition_screen.dart';
import '../learn_asl/learn_asl_screen.dart';
import '../live_detection/live_detection_screen.dart';
import '../model_performance/model_performance_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final cameraSupported = PlatformCapabilities.isLiveCameraSupported;

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const GestuLensLogo(size: 40, showGlow: false),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              AppConstants.appName,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                          IconButton(
                            tooltip: 'About',
                            onPressed: () {
                              showModalBottomSheet<void>(
                                context: context,
                                backgroundColor: AppColors.cardBackground,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(20),
                                  ),
                                ),
                                builder: (ctx) => Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    20,
                                    16,
                                    20,
                                    32,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        AppConstants.appName,
                                        style: Theme.of(ctx)
                                            .textTheme
                                            .titleLarge,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        AppConstants.tagline,
                                        style: Theme.of(ctx)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: AppColors.secondaryAccent,
                                            ),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        'Recognize ASL letters by live detection '
                                        'or by uploading an image. Core features '
                                        'work offline.',
                                        style: Theme.of(ctx).textTheme.bodySmall
                                            ?.copyWith(height: 1.45),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.settings_outlined),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      GlCard(
                        padding: const EdgeInsets.all(18),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Welcome to GestuLens',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Start with live detection or upload an image '
                                    'to recognize ASL alphabet gestures offline.',
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(height: 1.45),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            const GestuLensLogo(size: 78),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      ModelStatusBanner(
                        isAvailable: appState.inference.isModelAvailable,
                      ),
                      if (!cameraSupported) ...[
                        const SizedBox(height: 10),
                        Text(
                          'Live detection needs Android. Upload Image works here.',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppColors.secondaryAccent),
                        ),
                      ],
                      const SizedBox(height: 20),
                      GlPrimaryButton(
                        label: 'Start Live Detection',
                        icon: Icons.videocam_rounded,
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const LiveDetectionScreen(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      GlSecondaryButton(
                        label: 'Upload Image',
                        icon: Icons.image_outlined,
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const ImageRecognitionScreen(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 28),
                      SizedBox(
                        height: 128,
                        child: Row(
                          children: [
                            Expanded(
                              child: ExploreGridTile(
                                icon: Icons.menu_book_rounded,
                                title: 'Learn ASL Alphabet',
                                accent: AppColors.secondaryAccent,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const LearnAslScreen(),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ExploreGridTile(
                                icon: Icons.history_rounded,
                                title: 'Recognition History',
                                accent: AppColors.primaryAccent,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const HistoryScreen(),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ExploreGridTile(
                                icon: Icons.analytics_outlined,
                                title: 'Model Performance',
                                accent: AppColors.warning,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const ModelPerformanceScreen(),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      GlCard(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.secondaryAccent.withValues(
                                      alpha: 0.15,
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.info_outline,
                                    color: AppColors.secondaryAccent,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'How it Works',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '1. Capture a hand gesture with live detection or upload a photo.\n'
                              '2. The CNN model classifies among 29 ASL classes '
                              '(A–Z, SPACE, DELETE, NOTHING).\n'
                              '3. Confirmed letters form words you can copy, save, or hear.\n'
                              '4. All core recognition runs offline on your device.',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(height: 1.55),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
