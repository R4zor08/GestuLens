import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/app_state.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/gl_button.dart';
import '../../core/widgets/gl_card.dart';
import '../../core/widgets/screen_header.dart';

class ModelPerformanceScreen extends StatefulWidget {
  const ModelPerformanceScreen({super.key});

  @override
  State<ModelPerformanceScreen> createState() => _ModelPerformanceScreenState();
}

class _ModelPerformanceScreenState extends State<ModelPerformanceScreen> {
  Map<String, dynamic>? _metrics;
  bool _loading = true;
  bool _showDetails = false;

  @override
  void initState() {
    super.initState();
    _loadMetrics();
  }

  Future<void> _loadMetrics() async {
    try {
      final raw = await rootBundle.loadString(AppConstants.metricsAssetPath);
      final json = jsonDecode(raw) as Map<String, dynamic>;
      if (!mounted) return;
      setState(() {
        _metrics = json;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _metrics = null;
        _loading = false;
      });
    }
  }

  /// True when nested `evaluated` is set, or top-level numeric accuracy exists.
  bool get _evaluated {
    if (_metrics == null) return false;
    if (_metrics!['evaluated'] == true) return true;
    final accuracy =
        _metrics!['accuracy'] ??
        (_metrics!['metrics'] as Map<String, dynamic>?)?['accuracy'];
    return accuracy is num;
  }

  String get _averageLabel {
    final avg = _metrics?['average'] as String?;
    if (avg == null || avg.isEmpty) return '';
    return ' (${avg[0].toUpperCase()}${avg.substring(1)})';
  }

  String _metricValue(String key) {
    if (!_evaluated) return 'Not evaluated yet';
    final nested = _metrics!['metrics'] as Map<String, dynamic>?;
    final value = _metrics![key] ?? nested?[key];
    if (value == null) return 'Not evaluated yet';
    if (value is num) {
      final pct = value <= 1.0 ? value * 100 : value.toDouble();
      return '${pct.toStringAsFixed(2)}%';
    }
    return value.toString();
  }

  String _detail(String metricsKey, String? fallback) {
    final value = _metrics?[metricsKey];
    if (value == null) return fallback ?? 'Not specified';
    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    final inference = context.watch<AppState>().inference;
    final meta = inference.metadata;

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(title: 'Model Performance'),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : RefreshIndicator(
                        onRefresh: _loadMetrics,
                        color: AppColors.primaryAccent,
                        child: ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            GlCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Model Evaluation',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _evaluated
                                        ? 'Held-out test-set metrics from local evaluation export'
                                              '${_averageLabel.isEmpty ? "." : " —$_averageLabel averages."}'
                                        : 'Not evaluated yet. After training, export '
                                              'model_metrics.json into assets/data/.',
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          height: 1.45,
                                          color: _evaluated
                                              ? AppColors.success
                                              : AppColors.warning,
                                        ),
                                  ),
                                  if (_evaluated) ...[
                                    const SizedBox(height: 10),
                                    Text(
                                      'These scores are from a held-out image test split, '
                                      'not verified real-world camera accuracy.',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            height: 1.4,
                                            color: AppColors.warning,
                                          ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            GridView.count(
                              crossAxisCount: 2,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              mainAxisSpacing: 10,
                              crossAxisSpacing: 10,
                              childAspectRatio: 1.35,
                              children: [
                                _MetricCard(
                                  title: 'Accuracy',
                                  value: _metricValue('accuracy'),
                                  icon: Icons.gps_fixed,
                                  color: AppColors.primaryAccent,
                                ),
                                _MetricCard(
                                  title: 'Precision$_averageLabel',
                                  value: _metricValue('precision'),
                                  icon: Icons.center_focus_strong,
                                  color: AppColors.secondaryAccent,
                                ),
                                _MetricCard(
                                  title: 'Recall$_averageLabel',
                                  value: _metricValue('recall'),
                                  icon: Icons.replay_circle_filled,
                                  color: AppColors.success,
                                ),
                                _MetricCard(
                                  title: 'F1 Score$_averageLabel',
                                  value: _metricValue('f1_score'),
                                  icon: Icons.balance,
                                  color: AppColors.warning,
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            GlPrimaryButton(
                              label: _showDetails
                                  ? 'Hide model details'
                                  : 'Architecture, dataset, and export info',
                              icon: Icons.info_outline,
                              onPressed: () =>
                                  setState(() => _showDetails = !_showDetails),
                            ),
                            if (_showDetails) ...[
                              const SizedBox(height: 12),
                              GlCard(
                                child: Column(
                                  children: [
                                    _DetailRow(
                                      'Model name',
                                      _detail('model_name', meta.modelName),
                                    ),
                                    _DetailRow(
                                      'Architecture',
                                      _detail(
                                        'architecture',
                                        meta.architecture,
                                      ),
                                    ),
                                    _DetailRow(
                                      'Dataset',
                                      _detail(
                                        'dataset',
                                        'ASL Alphabet (Kaggle — grassknoted)',
                                      ),
                                    ),
                                    _DetailRow(
                                      'Total classes',
                                      _detail(
                                        'total_classes',
                                        '${meta.numClasses}',
                                      ),
                                    ),
                                    _DetailRow(
                                      'Training date',
                                      _detail(
                                        'training_date_utc',
                                        meta.exportDate,
                                      ),
                                    ),
                                    _DetailRow(
                                      'Evaluation split',
                                      _detail(
                                        'evaluation_split',
                                        'Not specified',
                                      ),
                                    ),
                                    _DetailRow(
                                      'Input size',
                                      '${meta.inputHeight}×${meta.inputWidth}×${meta.inputChannels}',
                                    ),
                                    _DetailRow(
                                      'Export formats',
                                      _metrics?['export_formats']?.toString() ?? '.tflite (mobile), .onnx (submission)',
                                    ),
                                    if (_metrics?['limitations'] != null)
                                      _DetailRow(
                                        'Limitations',
                                        _metrics!['limitations'].toString(),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              const _FigurePlaceholder(
                                title: 'Confusion matrix',
                              ),
                              const SizedBox(height: 10),
                              const _FigurePlaceholder(
                                title: 'Training / validation accuracy',
                              ),
                              const SizedBox(height: 10),
                              const _FigurePlaceholder(
                                title: 'Training / validation loss',
                              ),
                            ],
                            const SizedBox(height: 16),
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

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return GlCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const Spacer(),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: value == 'Not evaluated yet'
                  ? AppColors.secondaryText
                  : AppColors.mainText,
              fontWeight: FontWeight.w700,
              fontSize: value == 'Not evaluated yet' ? 13 : 18,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.mainText),
            ),
          ),
        ],
      ),
    );
  }
}

class _FigurePlaceholder extends StatelessWidget {
  const _FigurePlaceholder({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return GlCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.secondaryBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: _pending(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pending() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.insert_chart_outlined,
            color: AppColors.secondaryText,
            size: 36,
          ),
          SizedBox(height: 8),
          Text(
            'Figure assets not bundled',
            style: TextStyle(color: AppColors.secondaryText),
          ),
        ],
      ),
    );
  }
}
