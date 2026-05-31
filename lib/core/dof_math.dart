import 'formula_validity.dart';

/// 景深计算核心（单位：焦距/CoC 用 mm，物距/结果用 m）
class DofMath {
  /// 放大率（薄透镜）
  static double magnification(double focalLengthMm, double subjectDistanceM) {
    final s = subjectDistanceM * 1000;
    final f = focalLengthMm;
    if (s <= f) return double.infinity;
    return f / (s - f);
  }

  /// 超焦距 (m)
  static double hyperfocalDistanceM({
    required double focalLengthMm,
    required double fNumber,
    required double cocMm,
  }) {
    final f = focalLengthMm;
    final hMm = f + (f * f) / (fNumber * cocMm);
    return hMm / 1000;
  }

  /// 标准公式近界 (m)
  static double nearLimitStandardM({
    required double focalLengthMm,
    required double fNumber,
    required double cocMm,
    required double subjectDistanceM,
  }) {
    final f = focalLengthMm;
    final s = subjectDistanceM * 1000;
    final h = hyperfocalDistanceM(
      focalLengthMm: f,
      fNumber: fNumber,
      cocMm: cocMm,
    ) * 1000;

    final denom = h + s - 2 * f;
    if (denom <= 0) return 0;
    return (s * (h - f) / denom) / 1000;
  }

  /// 标准公式远界 (m)，返回 null 表示无穷远
  static double? farLimitStandardM({
    required double focalLengthMm,
    required double fNumber,
    required double cocMm,
    required double subjectDistanceM,
  }) {
    final f = focalLengthMm;
    final s = subjectDistanceM * 1000;
    final h = hyperfocalDistanceM(
      focalLengthMm: f,
      fNumber: fNumber,
      cocMm: cocMm,
    ) * 1000;

    if (s >= h - f) return null;

    final denom = h - s;
    if (denom <= 0) return null;
    return (s * (h - f) / denom) / 1000;
  }

  /// 微距总景深 (m)
  static double totalDofMacroM({
    required double fNumber,
    required double cocMm,
    required double magnification,
  }) {
    if (magnification <= 0 || magnification.isInfinite) return 0;
    final m = magnification;
    final dofMm = 2 * fNumber * cocMm * (m + 1) / (m * m);
    return dofMm / 1000;
  }

  /// 有效光圈（近摄）
  static double effectiveFNumber(double fNumber, double magnification) =>
      fNumber * (1 + magnification);

  /// 近似 DOF（远距）
  static double approximateDofM({
    required double focalLengthMm,
    required double fNumber,
    required double cocMm,
    required double subjectDistanceM,
  }) {
    final f = focalLengthMm;
    final s = subjectDistanceM * 1000;
    final dofMm = 2 * fNumber * cocMm * s * s / (f * f);
    return dofMm / 1000;
  }

  /// 完整景深计算
  static DofCalculationResult calculate({
    required double focalLengthMm,
    required double fNumber,
    required double cocMm,
    required double subjectDistanceM,
    double teleconverter = 1.0,
  }) {
    final effectiveFocal = focalLengthMm * teleconverter;
    final validity = FormulaValidityEvaluator.evaluate(
      focalLengthMm: effectiveFocal,
      subjectDistanceM: subjectDistanceM,
    );
    final m = validity.magnification;

    final hyperfocal = hyperfocalDistanceM(
      focalLengthMm: effectiveFocal,
      fNumber: fNumber,
      cocMm: cocMm,
    );

    double nearLimit;
    double? farLimit;
    double totalDof;
    double dofFront;
    double dofBehind;

    if (validity.mode == FormulaMode.macro ||
        subjectDistanceM * 1000 <= effectiveFocal * 1.01) {
      totalDof = totalDofMacroM(
        fNumber: effectiveFNumber(fNumber, m.isFinite ? m : 1),
        cocMm: cocMm,
        magnification: m.isFinite ? m : 1,
      );
      nearLimit = subjectDistanceM - totalDof / 2;
      farLimit = subjectDistanceM + totalDof / 2;
      dofFront = totalDof / 2;
      dofBehind = totalDof / 2;
    } else if (validity.mode == FormulaMode.transition) {
      final nearStd = nearLimitStandardM(
        focalLengthMm: effectiveFocal,
        fNumber: fNumber,
        cocMm: cocMm,
        subjectDistanceM: subjectDistanceM,
      );
      final farStd = farLimitStandardM(
        focalLengthMm: effectiveFocal,
        fNumber: fNumber,
        cocMm: cocMm,
        subjectDistanceM: subjectDistanceM,
      );
      final dofMacro = totalDofMacroM(
        fNumber: effectiveFNumber(fNumber, m),
        cocMm: cocMm,
        magnification: m,
      );

      final totalStd = farStd != null
          ? farStd - nearStd
          : approximateDofM(
              focalLengthMm: effectiveFocal,
              fNumber: fNumber,
              cocMm: cocMm,
              subjectDistanceM: subjectDistanceM,
            );

      totalDof = (totalStd + dofMacro) / 2;
      nearLimit = nearStd;
      farLimit = farStd;
      dofFront = subjectDistanceM - nearLimit;
      dofBehind = (farLimit ?? subjectDistanceM * 2) - subjectDistanceM;
    } else {
      nearLimit = nearLimitStandardM(
        focalLengthMm: effectiveFocal,
        fNumber: fNumber,
        cocMm: cocMm,
        subjectDistanceM: subjectDistanceM,
      );
      farLimit = farLimitStandardM(
        focalLengthMm: effectiveFocal,
        fNumber: fNumber,
        cocMm: cocMm,
        subjectDistanceM: subjectDistanceM,
      );
      dofFront = subjectDistanceM - nearLimit;
      if (farLimit != null) {
        dofBehind = farLimit - subjectDistanceM;
        totalDof = farLimit - nearLimit;
      } else {
        dofBehind = double.infinity;
        totalDof = double.infinity;
      }
    }

    final frontPct = totalDof.isFinite && totalDof > 0
        ? (dofFront / totalDof * 100).clamp(0.0, 100.0)
        : 50.0;

    return DofCalculationResult(
      nearLimitM: nearLimit.clamp(0.0, double.infinity),
      farLimitM: farLimit,
      totalDofM: totalDof,
      hyperfocalM: hyperfocal,
      dofFrontM: dofFront,
      dofBehindM: dofBehind,
      frontPercent: frontPct,
      behindPercent: 100 - frontPct,
      magnification: m,
      effectiveFNumber: effectiveFNumber(fNumber, m.isFinite ? m : 0),
      validity: validity,
      approximateDofM: approximateDofM(
        focalLengthMm: effectiveFocal,
        fNumber: fNumber,
        cocMm: cocMm,
        subjectDistanceM: subjectDistanceM,
      ),
    );
  }

  /// 同景别等效：匹配参考机位景深所需的焦距与光圈
  static EquivalentMatch matchEquivalentDof({
    required double refFocalMm,
    required double refFNumber,
    required double refCropFactor,
    required double targetCropFactor,
    required double subjectDistanceM,
    required double refCocMm,
    required double targetCocMm,
  }) {
    final refResult = calculate(
      focalLengthMm: refFocalMm,
      fNumber: refFNumber,
      cocMm: refCocMm,
      subjectDistanceM: subjectDistanceM,
    );

    // 同构图：f_target = f_ref * (crop_target / crop_ref)
    final matchedFocal =
        refFocalMm * (targetCropFactor / refCropFactor);
    // 等效光圈匹配景深
    final matchedFNumber =
        refFNumber * (targetCropFactor / refCropFactor);

    final targetResult = calculate(
      focalLengthMm: matchedFocal,
      fNumber: matchedFNumber,
      cocMm: targetCocMm,
      subjectDistanceM: subjectDistanceM,
    );

    final refEquivF = refFocalMm * refCropFactor;
    final refEquivN = refFNumber * refCropFactor;
    final targetEquivF = matchedFocal * targetCropFactor;
    final targetEquivN = matchedFNumber * targetCropFactor;

    double dofDiff = 0;
    double dofDiffPct = 0;
    if (refResult.totalDofM.isFinite && targetResult.totalDofM.isFinite) {
      dofDiff = targetResult.totalDofM - refResult.totalDofM;
      dofDiffPct = refResult.totalDofM > 0
          ? (dofDiff / refResult.totalDofM) * 100
          : 0;
    }

    return EquivalentMatch(
      matchedFocalMm: matchedFocal,
      matchedFNumber: matchedFNumber,
      refEquivalentFocal: refEquivF,
      refEquivalentAperture: refEquivN,
      targetEquivalentFocal: targetEquivF,
      targetEquivalentAperture: targetEquivN,
      refDofM: refResult.totalDofM,
      targetDofM: targetResult.totalDofM,
      dofDifferenceM: dofDiff,
      dofDifferencePercent: dofDiffPct,
      refResult: refResult,
      targetResult: targetResult,
    );
  }

}

class DofCalculationResult {
  const DofCalculationResult({
    required this.nearLimitM,
    required this.farLimitM,
    required this.totalDofM,
    required this.hyperfocalM,
    required this.dofFrontM,
    required this.dofBehindM,
    required this.frontPercent,
    required this.behindPercent,
    required this.magnification,
    required this.effectiveFNumber,
    required this.validity,
    required this.approximateDofM,
  });

  final double nearLimitM;
  final double? farLimitM;
  final double totalDofM;
  final double hyperfocalM;
  final double dofFrontM;
  final double dofBehindM;
  final double frontPercent;
  final double behindPercent;
  final double magnification;
  final double effectiveFNumber;
  final FormulaValidity validity;
  final double approximateDofM;
}

class EquivalentMatch {
  const EquivalentMatch({
    required this.matchedFocalMm,
    required this.matchedFNumber,
    required this.refEquivalentFocal,
    required this.refEquivalentAperture,
    required this.targetEquivalentFocal,
    required this.targetEquivalentAperture,
    required this.refDofM,
    required this.targetDofM,
    required this.dofDifferenceM,
    required this.dofDifferencePercent,
    required this.refResult,
    required this.targetResult,
  });

  final double matchedFocalMm;
  final double matchedFNumber;
  final double refEquivalentFocal;
  final double refEquivalentAperture;
  final double targetEquivalentFocal;
  final double targetEquivalentAperture;
  final double refDofM;
  final double targetDofM;
  final double dofDifferenceM;
  final double dofDifferencePercent;
  final DofCalculationResult refResult;
  final DofCalculationResult targetResult;
}

class SensorDofRow {
  const SensorDofRow({
    required this.sensorId,
    required this.sensorName,
    required this.cropFactor,
    required this.actualFocalMm,
    required this.actualFNumber,
    required this.equivFocalMm,
    required this.equivAperture,
    required this.dofResult,
  });

  final String sensorId;
  final String sensorName;
  final double cropFactor;
  final double actualFocalMm;
  final double actualFNumber;
  final double equivFocalMm;
  final double equivAperture;
  final DofCalculationResult dofResult;
}
