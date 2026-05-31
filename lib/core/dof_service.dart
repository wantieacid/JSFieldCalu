import '../core/dof_math.dart';
import '../core/sensor_presets.dart';

class DofService {
  static List<SensorDofRow> compareAllSensors({
    required double focalLengthMm,
    required double fNumber,
    required double subjectDistanceM,
    required SensorPreset refSensor,
  }) {
    final refCrop = refSensor.computedCropFactor;

    return SensorPresets.all.map((sensor) {
      final crop = sensor.computedCropFactor;
      final actualFocal = focalLengthMm * (crop / refCrop);
      final actualF = fNumber * (crop / refCrop);

      final result = DofMath.calculate(
        focalLengthMm: actualFocal,
        fNumber: actualF,
        cocMm: sensor.coc,
        subjectDistanceM: subjectDistanceM,
      );

      return SensorDofRow(
        sensorId: sensor.id,
        sensorName: sensor.name,
        cropFactor: crop,
        actualFocalMm: actualFocal,
        actualFNumber: actualF,
        equivFocalMm: actualFocal * crop,
        equivAperture: actualF * crop,
        dofResult: result,
      );
    }).toList()
      ..sort((a, b) {
        final aDof = a.dofResult.totalDofM;
        final bDof = b.dofResult.totalDofM;
        if (!aDof.isFinite && !bDof.isFinite) return 0;
        if (!aDof.isFinite) return 1;
        if (!bDof.isFinite) return -1;
        return aDof.compareTo(bDof);
      });
  }
}
