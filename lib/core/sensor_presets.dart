/// 传感器画幅预设
class SensorPreset {
  const SensorPreset({
    required this.id,
    required this.name,
    required this.diagonalMm,
    this.cocMm,
    this.cropFactor,
  });

  final String id;
  final String name;
  final double diagonalMm;
  final double? cocMm;
  final double? cropFactor;

  double get coc => cocMm ?? diagonalMm / 1500;

  static const double fullFrameDiagonal = 43.27;

  double get computedCropFactor =>
      cropFactor ?? fullFrameDiagonal / diagonalMm;
}

class SensorPresets {
  SensorPresets._();

  static const List<SensorPreset> all = [
    SensorPreset(
      id: 'medium_format_645',
      name: '中画幅 645',
      diagonalMm: 69.0,
      cocMm: 0.045,
      cropFactor: 0.63,
    ),
    SensorPreset(
      id: 'medium_format_gfx',
      name: '中画幅 GFX (44×33)',
      diagonalMm: 55.0,
      cocMm: 0.037,
      cropFactor: 0.79,
    ),
    SensorPreset(
      id: 'full_frame',
      name: '全画幅 35mm',
      diagonalMm: 43.27,
      cocMm: 0.03,
      cropFactor: 1.0,
    ),
    SensorPreset(
      id: 'aps_c_nikon',
      name: 'APS-C (Nikon/Sony 1.5×)',
      diagonalMm: 28.2,
      cocMm: 0.019,
      cropFactor: 1.5,
    ),
    SensorPreset(
      id: 'aps_c_canon',
      name: 'APS-C (Canon 1.6×)',
      diagonalMm: 26.7,
      cocMm: 0.018,
      cropFactor: 1.6,
    ),
    SensorPreset(
      id: 'm43',
      name: 'M43 (4/3)',
      diagonalMm: 21.6,
      cocMm: 0.015,
      cropFactor: 2.0,
    ),
    SensorPreset(
      id: 'one_inch',
      name: '1" 传感器',
      diagonalMm: 15.86,
      cocMm: 0.011,
      cropFactor: 2.7,
    ),
    SensorPreset(
      id: 'smartphone',
      name: '手机主摄 (约 1/1.3")',
      diagonalMm: 10.0,
      cocMm: 0.007,
      cropFactor: 4.3,
    ),
  ];

  static SensorPreset byId(String id) =>
      all.firstWhere((p) => p.id == id, orElse: () => all[2]);

  static SensorPreset custom(double diagonalMm, {double? cocMm}) =>
      SensorPreset(
        id: 'custom',
        name: '自定义',
        diagonalMm: diagonalMm,
        cocMm: cocMm,
      );
}
