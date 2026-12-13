import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/app_state.dart';
import '../../core/services/history_service.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/gl_card.dart';
import '../../core/widgets/screen_header.dart';
import '../interpretation/interpretation_screen.dart';

class SignToTextScreen extends StatefulWidget {
  const SignToTextScreen({super.key});

  @override
  State<SignToTextScreen> createState() => _SignToTextScreenState();
}

class _SignToTextScreenState extends State<SignToTextScreen> {
  late final TextEditingController _controller;
  bool _speaking = false;

  @override
  void initState() {
    super.initState();
    final text = context.read<AppState>().recognition.builtText;
    _controller = TextEditingController(text: text);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _sync(String value) {
    context.read<AppState>().recognition.setBuiltText(value);
    setState(() {});
  }

  Future<void> _copy() async {
    if (_controller.text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: _controller.text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Copied to clipboard.')));
  }

  Future<void> _speak() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() => _speaking = true);
    await context.read<AppState>().tts.speak(text);
    if (mounted) setState(() => _speaking = false);
  }

  Future<void> _save() async {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter text before saving.')),
      );
      return;
    }
    await context.read<AppState>().history.save(
      text: text,
      method: RecognitionMethod.manual,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saved to recognition history.')),
    );
  }

  void _append(String value) {
    final next = '${_controller.text}$value';
    _controller
      ..text = next
      ..selection = TextSelection.collapsed(offset: next.length);
    _sync(next);
  }

  void _deleteLast() {
    final text = _controller.text;
    if (text.isEmpty) return;
    final next = text.substring(0, text.length - 1);
    _controller
      ..text = next
      ..selection = TextSelection.collapsed(offset: next.length);
    _sync(next);
  }

  void _clear() {
    _controller.clear();
    _sync('');
  }

  void _addLetterDialog() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final letter in 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split(''))
                ActionChip(
                  label: Text(letter),
                  onPressed: () {
                    Navigator.pop(ctx);
                    _append(letter);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final suggestion = context.watch<AppState>().knowledge.suggestForText(
      _controller.text,
    );

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(title: 'Sign to Text'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    GlCard(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                      child: TextField(
                        controller: _controller,
                        onChanged: _sync,
                        maxLines: 5,
                        minLines: 4,
                        cursorColor: AppColors.primaryAccent,
                        style: Theme.of(context).textTheme.headlineSmall,
                        decoration: const InputDecoration(
                          hintText: 'Recognized text will appear here…',
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _ToolTile(
                            icon: Icons.add,
                            label: 'Add Letter',
                            onTap: _addLetterDialog,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ToolTile(
                            icon: Icons.space_bar,
                            label: 'Space',
                            onTap: () => _append(' '),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ToolTile(
                            icon: Icons.backspace_outlined,
                            label: 'Delete',
                            onTap: _deleteLast,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ToolTile(
                            icon: Icons.clear,
                            label: 'Clear',
                            iconColor: AppColors.error,
                            onTap: _clear,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _ToolTile(
                            icon: Icons.copy_rounded,
                            label: 'Copy',
                            onTap: _copy,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ToolTile(
                            icon: Icons.volume_up_rounded,
                            label: _speaking ? 'Speaking' : 'Speak',
                            onTap: _speaking ? null : _speak,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ToolTile(
                            icon: Icons.save_outlined,
                            label: 'Save',
                            onTap: _save,
                          ),
                        ),
                      ],
                    ),
                    if (suggestion != null) ...[
                      const SizedBox(height: 16),
                      GlCard(
                        borderColor: AppColors.primaryAccent.withValues(
                          alpha: 0.45,
                        ),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => InterpretationScreen(
                                recognizedText: _controller.text,
                                suggestion: suggestion,
                              ),
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            const Icon(
                              Icons.lightbulb_outline,
                              color: AppColors.primaryAccent,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Suggestion: ${suggestion.suggestion}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Tap for Text Interpretation',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right,
                              color: AppColors.secondaryText,
                            ),
                          ],
                        ),
                      ),
                    ],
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

class _ToolTile extends StatelessWidget {
  const _ToolTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          height: 84,
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: iconColor ?? AppColors.primaryAccent, size: 24),
              const SizedBox(height: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.mainText,
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
