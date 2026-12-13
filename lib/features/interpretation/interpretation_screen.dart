import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/knowledge_service.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/gl_card.dart';
import '../../core/widgets/screen_header.dart';

/// Offline pre-answered interpretation view matching the showcase layout.
class InterpretationScreen extends StatelessWidget {
  const InterpretationScreen({
    super.key,
    required this.recognizedText,
    required this.suggestion,
  });

  final String recognizedText;
  final PhraseSuggestion suggestion;

  @override
  Widget build(BuildContext context) {
    final displayText = recognizedText.trim().isEmpty
        ? suggestion.match
        : recognizedText.trim().toUpperCase();

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(title: 'Text Interpretation'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    GlCard(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Recognized text',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  displayText,
                                  style: Theme.of(context)
                                      .textTheme
                                      .displaySmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.mainText,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () async {
                              await Clipboard.setData(
                                ClipboardData(text: displayText),
                              );
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Copied.')),
                                );
                              }
                            },
                            icon: const Icon(
                              Icons.copy_rounded,
                              color: AppColors.primaryAccent,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    GlCard(
                      borderColor: AppColors.primaryAccent.withValues(
                        alpha: 0.4,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Meaning / Suggestion',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            suggestion.suggestion,
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(color: AppColors.primaryAccent),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            suggestion.explanation,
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
                            'Example Usage',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '"${suggestion.suggestion}" can be practiced as '
                            'fingerspelled letters in GestuLens.',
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
                      borderColor: AppColors.warning.withValues(alpha: 0.4),
                      child: Text(
                        'This is a local offline interpretation from a predefined '
                        'knowledge base — not a full ASL grammar translation.',
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: AppColors.warning, height: 1.45),
                      ),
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
