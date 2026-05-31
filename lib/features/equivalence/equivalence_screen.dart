import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app.dart';
import '../../providers/dof_providers.dart';
import '../../widgets/camera_setup_panel.dart';

enum EquivalenceViewMode { dual, multi }

final equivalenceViewModeProvider =
    StateProvider<EquivalenceViewMode>((ref) => EquivalenceViewMode.dual);

class EquivalenceScreen extends ConsumerWidget {
  const EquivalenceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(equivalenceViewModeProvider);
    final validity = ref.watch(dofResultProvider).validity;

    return Scaffold(
      appBar: AppBar(
        title: const Text('同景别对比'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SegmentedButton<EquivalenceViewMode>(
              segments: const [
                ButtonSegment(
                  value: EquivalenceViewMode.dual,
                  label: Text('双机位对比'),
                  icon: Icon(Icons.compare),
                ),
                ButtonSegment(
                  value: EquivalenceViewMode.multi,
                  label: Text('多画幅一览'),
                  icon: Icon(Icons.table_chart),
                ),
              ],
              selected: {mode},
              onSelectionChanged: (s) {
                ref.read(equivalenceViewModeProvider.notifier).state = s.first;
              },
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Material(
              color: AppTheme.accentWarm.withValues(alpha: 0.1),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(Icons.info_outline,
                        size: 18, color: AppTheme.accentWarm),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        validity.equivalenceHint,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: mode == EquivalenceViewMode.dual
                  ? const _DualCompareView()
                  : const _MultiSensorView(),
            ),
          ],
        ),
      ),
    );
  }
}

class _DualCompareView extends ConsumerWidget {
  const _DualCompareView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final match = ref.watch(equivalenceMatchProvider);
    final fmt = (double m) => formatDoFRef(ref, m);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, c) {
              final wide = c.maxWidth >= 900;
              final panels = [
                CameraSetupPanel(
                  setupProvider: setupAProvider,
                  title: '参考机位 A',
                ),
                _MatchCard(match: match, fmt: fmt),
                CameraSetupPanel(
                  setupProvider: setupBProvider,
                  title: '对比机位 B',
                  showDistance: false,
                ),
              ];
              if (wide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: panels[0]),
                    Expanded(child: panels[1]),
                    Expanded(child: panels[2]),
                  ],
                );
              }
              return Column(children: panels);
            },
          ),
        ],
      ),
    );
  }
}

class _MatchCard extends StatelessWidget {
  const _MatchCard({required this.match, required this.fmt});

  final dynamic match;
  final String Function(double) fmt;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppTheme.dofZone.withValues(alpha: 0.4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '等效匹配',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            Text(
              'B 为匹配 A 景深需：',
              style: TextStyle(color: Colors.grey.shade700),
            ),
            const SizedBox(height: 8),
            Text(
              '${match.matchedFocalMm.toStringAsFixed(1)} mm · f/${match.matchedFNumber.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.accent,
              ),
            ),
            const Divider(height: 24),
            _row('A 等效焦距', '${match.refEquivalentFocal.toStringAsFixed(0)} mm'),
            _row('A 等效光圈', 'f/${match.refEquivalentAperture.toStringAsFixed(2)}'),
            _row('B 等效焦距', '${match.targetEquivalentFocal.toStringAsFixed(0)} mm'),
            _row('B 等效光圈', 'f/${match.targetEquivalentAperture.toStringAsFixed(2)}'),
            const Divider(height: 24),
            _row('A 总景深', match.refDofM.isFinite ? fmt(match.refDofM) : '∞'),
            _row('B 总景深', match.targetDofM.isFinite ? fmt(match.targetDofM) : '∞'),
            _row(
              '景深差',
              '${fmt(match.dofDifferenceM.abs())} (${match.dofDifferencePercent.toStringAsFixed(1)}%)',
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [Text(k), Text(v, style: const TextStyle(fontWeight: FontWeight.w600))],
        ),
      );
}

class _MultiSensorView extends ConsumerWidget {
  const _MultiSensorView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rows = ref.watch(multiSensorRowsProvider);
    final setup = ref.watch(setupAProvider);
    final fmt = (double m) => formatDoFRef(ref, m);

    final maxDof = rows
        .where((r) => r.dofResult.totalDofM.isFinite)
        .map((r) => r.dofResult.totalDofM)
        .fold<double>(0, (a, b) => a > b ? a : b);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CameraSetupPanel(
            setupProvider: setupAProvider,
            title: '参考机位（${setup.sensor.name}）',
          ),
          const SizedBox(height: 16),
          Text(
            '同构图各画幅景深（由浅到深）',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          ...rows.map((row) {
            final dof = row.dofResult.totalDofM;
            final barWidth = dof.isFinite && maxDof > 0 ? dof / maxDof : 0.0;
            final isRef = row.sensorId == setup.sensorId;

            return Card(
              color: isRef ? AppTheme.dofZone.withValues(alpha: 0.35) : null,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            row.sensorName,
                            style: TextStyle(
                              fontWeight: isRef ? FontWeight.bold : FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          dof.isFinite ? fmt(dof) : '∞',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${row.actualFocalMm.toStringAsFixed(0)}mm f/${row.actualFNumber.toStringAsFixed(1)} '
                      '→ 等效 ${row.equivFocalMm.toStringAsFixed(0)}mm f/${row.equivAperture.toStringAsFixed(1)}',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: barWidth.clamp(0.05, 1.0),
                        minHeight: 8,
                        backgroundColor: Colors.grey.shade200,
                        color: AppTheme.accent,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
