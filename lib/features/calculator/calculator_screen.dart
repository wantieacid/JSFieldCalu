import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app.dart';
import '../../providers/dof_providers.dart';
import '../../widgets/camera_setup_panel.dart';
import '../../widgets/dof_range_bar.dart';
import '../../widgets/validity_badge.dart';

class CalculatorScreen extends ConsumerWidget {
  const CalculatorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(dofResultProvider);
    final useFeet = ref.watch(useFeetProvider);

    String fmt(double m) => formatDoFRef(ref, m);

    return Scaffold(
      appBar: AppBar(
        title: const Text('景深计算'),
        actions: [
          TextButton.icon(
            onPressed: () => ref.read(useFeetProvider.notifier).toggle(),
            icon: Icon(useFeet ? Icons.straighten : Icons.square_foot),
            label: Text(useFeet ? '英尺' : '米'),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 800;
            final input = CameraSetupPanel(
              setupProvider: setupAProvider,
              title: '拍摄参数',
            );
            final output = _ResultsPanel(result: result, fmt: fmt);

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: input),
                        const SizedBox(width: 16),
                        Expanded(child: output),
                      ],
                    )
                  : Column(
                      children: [
                        input,
                        const SizedBox(height: 16),
                        output,
                      ],
                    ),
            );
          },
        ),
      ),
      floatingActionButton: null,
    );
  }
}

class _ResultsPanel extends ConsumerWidget {
  const _ResultsPanel({required this.result, required this.fmt});

  final dynamic result;
  final String Function(double) fmt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setup = ref.watch(setupAProvider);
    final notifier = ref.read(setupAProvider.notifier);

    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '计算结果',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                ValidityPanel(validity: result.validity),
                const SizedBox(height: 16),
                _resultRow('近界', fmt(result.nearLimitM)),
                _resultRow(
                  '远界',
                  result.farLimitM != null ? fmt(result.farLimitM!) : '∞',
                ),
                _resultRow(
                  '总景深',
                  result.totalDofM.isFinite ? fmt(result.totalDofM) : '∞',
                  highlight: true,
                ),
                _resultRow('超焦距', fmt(result.hyperfocalM)),
                const Divider(height: 24),
                _resultRow(
                  '前景深 / 后景深',
                  '${result.frontPercent.toStringAsFixed(0)}% / ${result.behindPercent.toStringAsFixed(0)}%',
                ),
                _resultRow(
                  '放大率 m',
                  result.magnification.isFinite
                      ? result.magnification.toStringAsFixed(4)
                      : '—',
                ),
                _resultRow(
                  '有效光圈',
                  'f/${result.effectiveFNumber.toStringAsFixed(2)}',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: DofRangeBar(
              nearM: result.nearLimitM,
              focusM: setup.subjectDistanceM,
              farM: result.farLimitM,
              formatDistance: (m) => formatDoFRef(ref, m),
              onFocusChanged: (m) {
                notifier.update((s) => s.copyWith(subjectDistanceM: m));
              },
              maxM: (result.farLimitM ?? setup.subjectDistanceM * 3)
                  .clamp(10, 100)
                  .toDouble(),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          color: AppTheme.dofZone.withValues(alpha: 0.3),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result.validity.focusDistanceHint,
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  result.validity.magnificationHint,
                  style: const TextStyle(fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _resultRow(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade700)),
          Text(
            value,
            style: TextStyle(
              fontWeight: highlight ? FontWeight.bold : FontWeight.w600,
              fontSize: highlight ? 18 : 15,
              color: highlight ? AppTheme.accent : null,
            ),
          ),
        ],
      ),
    );
  }
}
