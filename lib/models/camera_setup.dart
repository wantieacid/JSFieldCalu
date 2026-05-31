import '../core/sensor_presets.dart';

class CameraSetup {
  const CameraSetup({
    this.sensorId = 'full_frame',
    this.focalLengthMm = 50,
    this.fNumber = 2.8,
    this.subjectDistanceM = 5,
    this.teleconverter = 1.0,
    this.customCocMm,
    this.customDiagonalMm,
  });

  final String sensorId;
  final double focalLengthMm;
  final double fNumber;
  final double subjectDistanceM;
  final double teleconverter;
  final double? customCocMm;
  final double? customDiagonalMm;

  SensorPreset get sensor {
    if (sensorId == 'custom' && customDiagonalMm != null) {
      return SensorPresets.custom(
        customDiagonalMm!,
        cocMm: customCocMm,
      );
    }
    return SensorPresets.byId(sensorId);
  }

  double get coc => customCocMm ?? sensor.coc;

  CameraSetup copyWith({
    String? sensorId,
    double? focalLengthMm,
    double? fNumber,
    double? subjectDistanceM,
    double? teleconverter,
    double? customCocMm,
    double? customDiagonalMm,
    bool clearCustomCoc = false,
  }) {
    return CameraSetup(
      sensorId: sensorId ?? this.sensorId,
      focalLengthMm: focalLengthMm ?? this.focalLengthMm,
      fNumber: fNumber ?? this.fNumber,
      subjectDistanceM: subjectDistanceM ?? this.subjectDistanceM,
      teleconverter: teleconverter ?? this.teleconverter,
      customCocMm: clearCustomCoc ? null : (customCocMm ?? this.customCocMm),
      customDiagonalMm: customDiagonalMm ?? this.customDiagonalMm,
    );
  }
}
