import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/app_state.dart';
import '../../core/services/knowledge_service.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/gl_card.dart';
import '../../core/widgets/screen_header.dart';
import 'letter_detail_screen.dart';

class LearnAslScreen extends StatefulWidget {
  const LearnAslScreen({super.key});

  @override
  State<LearnAslScreen> createState() => _LearnAslScreenState();
}

class _LearnAslScreenState extends State<LearnAslScreen> {
  String _selected = 'A';

  @override
  Widget build(BuildContext context) {
    final knowledge = context.watch<AppState>().knowledge;
    final letters = knowledge.letters.isEmpty
        ? List.generate(
            26,
            (i) => AslLetterInfo(
              letter: String.fromCharCode(65 + i),
              description: '',
              practiceTip: '',
              involvesMotion: i == 9 || i == 25,
            ),
          )
        : knowledge.letters;

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(title: 'Learn ASL Alphabet'),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1,
                  ),
                  itemCount: letters.length,
                  itemBuilder: (context, index) {
                    final info = letters[index];
                    final selected = info.letter == _selected;
                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          setState(() => _selected = info.letter);
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => LetterDetailScreen(info: info),
                            ),
                          );
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.primaryAccent.withValues(alpha: 0.2)
                                : AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected
                                  ? AppColors.primaryAccent
                                  : AppColors.border,
                              width: selected ? 2 : 1,
                            ),
                          ),
                          child: Stack(
                            children: [
                              Center(
                                child: Text(
                                  info.letter,
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(
                                        color: selected
                                            ? AppColors.primaryAccent
                                            : AppColors.mainText,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ),
                              if (info.involvesMotion)
                                const Positioned(
                                  top: 4,
                                  right: 4,
                                  child: Icon(
                                    Icons.motion_photos_on_outlined,
                                    size: 12,
                                    color: AppColors.warning,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: GlCard(
                  borderColor: AppColors.warning.withValues(alpha: 0.4),
                  child: Text(
                    'J and Z involve movement and may not be recognized '
                    'reliably from static images.',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: AppColors.warning, height: 1.4),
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
