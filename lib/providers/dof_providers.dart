import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/dof_math.dart';
import '../core/dof_service.dart';
import '../core/units.dart';
import '../models/camera_setup.dart';

final sharedPreferencesProvider = FutureProvider<SharedPreferences>((ref) async {
  return SharedPreferences.getInstance();
});

final useFeetProvider = StateNotifierProvider<BoolNotifier, bool>((ref) {
  return BoolNotifier(false, 'use_feet', ref);
});

final setupAProvider = StateNotifierProvider<CameraSetupNotifier, CameraSetup>(
  (ref) => CameraSetupNotifier(ref, 'setup_a'),
);

final setupBProvider = StateNotifierProvider<CameraSetupNotifier, CameraSetup>(
  (ref) => CameraSetupNotifier(
    ref,
    'setup_b',
    initial: const CameraSetup(sensorId: 'aps_c_nikon', focalLengthMm: 35),
  ),
);

final dofResultProvider = Provider<DofCalculationResult>((ref) {
  final setup = ref.watch(setupAProvider);
  return DofMath.calculate(
    focalLengthMm: setup.focalLengthMm,
    fNumber: setup.fNumber,
    cocMm: setup.coc,
    subjectDistanceM: setup.subjectDistanceM,
    teleconverter: setup.teleconverter,
  );
});

final equivalenceMatchProvider = Provider<EquivalentMatch>((ref) {
  final a = ref.watch(setupAProvider);
  final b = ref.watch(setupBProvider);
  return DofMath.matchEquivalentDof(
    refFocalMm: a.focalLengthMm,
    refFNumber: a.fNumber,
    refCropFactor: a.sensor.computedCropFactor,
    targetCropFactor: b.sensor.computedCropFactor,
    subjectDistanceM: a.subjectDistanceM,
    refCocMm: a.coc,
    targetCocMm: b.coc,
  );
});

final multiSensorRowsProvider = Provider<List<SensorDofRow>>((ref) {
  final setup = ref.watch(setupAProvider);
  return DofService.compareAllSensors(
    focalLengthMm: setup.focalLengthMm,
    fNumber: setup.fNumber,
    subjectDistanceM: setup.subjectDistanceM,
    refSensor: setup.sensor,
  );
});

class BoolNotifier extends StateNotifier<bool> {
  BoolNotifier(super.initial, this._key, this._ref);

  final String _key;
  final Ref _ref;

  Future<void> load() async {
    final prefs = await _ref.read(sharedPreferencesProvider.future);
    state = prefs.getBool(_key) ?? state;
  }

  Future<void> toggle() async {
    state = !state;
    final prefs = await _ref.read(sharedPreferencesProvider.future);
    await prefs.setBool(_key, state);
  }
}

class CameraSetupNotifier extends StateNotifier<CameraSetup> {
  CameraSetupNotifier(this._ref, this._prefix, {CameraSetup? initial})
      : super(initial ?? const CameraSetup()) {
    _load();
  }

  final Ref _ref;
  final String _prefix;

  Future<void> _load() async {
    try {
      final prefs = await _ref.read(sharedPreferencesProvider.future);
      final sensorId = prefs.getString('${_prefix}_sensor') ?? state.sensorId;
      state = CameraSetup(
        sensorId: sensorId,
        focalLengthMm: prefs.getDouble('${_prefix}_focal') ?? state.focalLengthMm,
        fNumber: prefs.getDouble('${_prefix}_f') ?? state.fNumber,
        subjectDistanceM:
            prefs.getDouble('${_prefix}_dist') ?? state.subjectDistanceM,
        teleconverter: prefs.getDouble('${_prefix}_tc') ?? state.teleconverter,
      );
    } catch (_) {}
  }

  Future<void> _save() async {
    try {
      final prefs = await _ref.read(sharedPreferencesProvider.future);
      await prefs.setString('${_prefix}_sensor', state.sensorId);
      await prefs.setDouble('${_prefix}_focal', state.focalLengthMm);
      await prefs.setDouble('${_prefix}_f', state.fNumber);
      await prefs.setDouble('${_prefix}_dist', state.subjectDistanceM);
      await prefs.setDouble('${_prefix}_tc', state.teleconverter);
    } catch (_) {}
  }

  void update(CameraSetup Function(CameraSetup) fn) {
    state = fn(state);
    _save();
  }
}

String formatDistanceRef(WidgetRef ref, double meters, {int decimals = 2}) {
  final useFeet = ref.watch(useFeetProvider);
  return UnitConverter.formatDistance(meters, useFeet, decimals: decimals);
}

String formatDoFRef(WidgetRef ref, double meters) {
  final useFeet = ref.watch(useFeetProvider);
  return UnitConverter.formatDoF(meters, useFeet);
}
