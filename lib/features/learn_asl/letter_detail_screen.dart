import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/knowledge_service.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/gl_button.dart';
import '../../core/widgets/gl_card.dart';
import '../../core/widgets/screen_header.dart';
import '../live_detection/live_detection_screen.dart';

class LetterDetailScreen extends StatelessWidget {
  const LetterDetailScreen({super.key, required this.info});

  final AslLetterInfo info;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              ScreenHeader(title: 'Letter ${info.letter}'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    GlCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.secondaryBackground,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: info.imageAsset != null
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(14),
                                        child: Image.asset(
                                          info.imageAsset!,
                                          fit: BoxFit.contain,
                                          errorBuilder:
                                              (context, error, stackTrace) =>
                                                  _GesturePlaceholder(
                                                    letter: info.letter,
                                                  ),
                                        ),
                                      )
                                    : _GesturePlaceholder(letter: info.letter),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 2,
                            child: Center(
                              child: Text(
                                info.letter,
                                style: Theme.of(context).textTheme.displayLarge
                                    ?.copyWith(
                                      color: AppColors.primaryAccent,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 72,
                                    ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    GlCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Gesture Description',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            info.description.isEmpty
                                ? 'ASL handshape for the letter ${info.letter}.'
                                : info.description,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: AppColors.mainText,
                                  height: 1.45,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    GlCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Practice Instruction',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            info.practiceTip.isEmpty
                                ? 'Hold the handshape steady in good lighting, '
                                      'palm facing the camera.'
                                : info.practiceTip,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: AppColors.mainText,
                                  height: 1.45,
                                ),
                          ),
                        ],
                      ),
                    ),
                    if (info.involvesMotion) ...[
                      const SizedBox(height: 12),
                      GlCard(
                        borderColor: AppColors.warning.withValues(alpha: 0.45),
                        child: Text(
                          'This letter involves movement. A static CNN may not '
                          'recognize it reliably.',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppColors.warning, height: 1.4),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    GlPrimaryButton(
                      label: 'Practice with Camera',
                      icon: Icons.videocam_rounded,
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const LiveDetectionScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GesturePlaceholder extends StatelessWidget {
  const _GesturePlaceholder({required this.letter});

  final String letter;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.sign_language_rounded,
            size: 40,
            color: AppColors.secondaryText,
          ),
          const SizedBox(height: 8),
          Text(
            'ASL “$letter”',
            style: const TextStyle(color: AppColors.secondaryText),
          ),
        ],
      ),
    );
  }
}
