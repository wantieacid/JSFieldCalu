class UnitConverter {
  static const double metersToFeet = 3.28084;
  static const double mmToInches = 0.0393701;

  static double distanceToMeters(double value, bool useFeet) =>
      useFeet ? value / metersToFeet : value;

  static double distanceFromMeters(double meters, bool useFeet) =>
      useFeet ? meters * metersToFeet : meters;

  static String distanceLabel(bool useFeet) => useFeet ? 'ft' : 'm';

  static String formatDistance(double meters, bool useFeet, {int decimals = 2}) {
    final v = distanceFromMeters(meters, useFeet);
    if (v >= 1000) {
      return '${(v / 1000).toStringAsFixed(decimals)} km';
    }
    if (useFeet && v >= 5280) {
      return '${(v / 5280).toStringAsFixed(decimals)} mi';
    }
    return '${v.toStringAsFixed(decimals)} ${distanceLabel(useFeet)}';
  }

  static String formatDoF(double meters, bool useFeet) {
    if (meters >= 1000) {
      return formatDistance(meters, useFeet, decimals: 1);
    }
    if (meters >= 1) {
      return formatDistance(meters, useFeet, decimals: 2);
    }
    final mm = meters * 1000;
    if (mm >= 10) {
      return '${mm.toStringAsFixed(1)} mm';
    }
    return '${mm.toStringAsFixed(2)} mm';
  }
}
