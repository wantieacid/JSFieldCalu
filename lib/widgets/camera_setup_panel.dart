import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/sensor_presets.dart';
import '../../models/camera_setup.dart';
import '../../providers/dof_providers.dart';
import '../../widgets/param_slider.dart';

class CameraSetupPanel extends ConsumerWidget {
  const CameraSetupPanel({
    super.key,
    required this.setupProvider,
    required this.title,
    this.showDistance = true,
  });

  final StateNotifierProvider<CameraSetupNotifier, CameraSetup> setupProvider;
  final String title;
  final bool showDistance;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setup = ref.watch(setupProvider);
    final notifier = ref.read(setupProvider.notifier);
    final useFeet = ref.watch(useFeetProvider);

    final distDisplay = useFeet
        ? setup.subjectDistanceM * 3.28084
        : setup.subjectDistanceM;
    final distMin = useFeet ? 1.0 : 0.3;
    final distMax = useFeet ? 164.0 : 50.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: setup.sensorId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: '传感器画幅',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              items: [
                ...SensorPresets.all.map(
                  (s) => DropdownMenuItem(value: s.id, child: Text(s.name)),
                ),
              ],
              onChanged: (id) {
                if (id != null) {
                  notifier.update((s) => s.copyWith(sensorId: id));
                }
              },
            ),
            const SizedBox(height: 16),
            ParamSlider(
              label: '焦距',
              value: setup.focalLengthMm,
              min: 8,
              max: 600,
              divisions: 592,
              suffix: 'mm',
              onChanged: (v) =>
                  notifier.update((s) => s.copyWith(focalLengthMm: v)),
            ),
            ParamSlider(
              label: '光圈',
              value: setup.fNumber,
              min: 0.95,
              max: 32,
              divisions: 100,
              suffix: '',
              formatValue: (v) => 'f/${v.toStringAsFixed(1)}',
              onChanged: (v) => notifier.update((s) => s.copyWith(fNumber: v)),
            ),
            if (showDistance)
              ParamSlider(
                label: '对焦距离',
                value: distDisplay.clamp(distMin, distMax),
                min: distMin,
                max: distMax,
                divisions: 200,
                suffix: useFeet ? 'ft' : 'm',
                onChanged: (v) {
                  final meters =
                      useFeet ? v / 3.28084 : v;
                  notifier.update((s) => s.copyWith(subjectDistanceM: meters));
                },
              ),
          ],
        ),
      ),
    );
  }
}
