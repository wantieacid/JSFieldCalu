enum DistanceUnit {
  meters,
  feet,
}

enum FormulaMode {
  standard,
  transition,
  macro,
}

enum ValidityLevel {
  good,
  caution,
  poor,
}

class FormulaValidity {
  const FormulaValidity({
    required this.mode,
    required this.magnification,
    required this.subjectDistanceRatio,
    required this.focusDistanceLevel,
    required this.magnificationLevel,
    required this.equivalenceLevel,
    required this.modeDescription,
    required this.focusDistanceHint,
    required this.magnificationHint,
    required this.equivalenceHint,
  });

  final FormulaMode mode;
  final double magnification;
  final double subjectDistanceRatio;
  final ValidityLevel focusDistanceLevel;
  final ValidityLevel magnificationLevel;
  final ValidityLevel equivalenceLevel;
  final String modeDescription;
  final String focusDistanceHint;
  final String magnificationHint;
  final String equivalenceHint;
}

class FormulaValidityEvaluator {
  static FormulaValidity evaluate({
    required double focalLengthMm,
    required double subjectDistanceM,
  }) {
    final s = subjectDistanceM * 1000;
    final f = focalLengthMm;

    if (s <= f) {
      return FormulaValidity(
        mode: FormulaMode.macro,
        magnification: double.infinity,
        subjectDistanceRatio: s / f,
        focusDistanceLevel: ValidityLevel.poor,
        magnificationLevel: ValidityLevel.poor,
        equivalenceLevel: ValidityLevel.poor,
        modeDescription: '微距公式',
        focusDistanceHint: '对焦距离必须大于焦距',
        magnificationHint: '物距过近，请使用微距模式',
        equivalenceHint: '同景别等效规则不适用',
      );
    }

    final m = f / (s - f);
    final ratio = s / f;

    FormulaMode mode;
    String modeDescription;
    if (m < 0.05 && ratio >= 10) {
      mode = FormulaMode.standard;
      modeDescription = '标准薄透镜公式';
    } else if (m > 0.25 || ratio < 3) {
      mode = FormulaMode.macro;
      modeDescription = '微距放大率公式';
    } else {
      mode = FormulaMode.transition;
      modeDescription = '过渡区（双公式参考）';
    }

    ValidityLevel focusLevel;
    String focusHint;
    if (ratio >= 10) {
      focusLevel = ValidityLevel.good;
      focusHint = 's/f = ${ratio.toStringAsFixed(1)}，高精度适用';
    } else if (ratio >= 3) {
      focusLevel = ValidityLevel.caution;
      focusHint = 's/f = ${ratio.toStringAsFixed(1)}，可用但误差增大';
    } else {
      focusLevel = ValidityLevel.poor;
      focusHint = 's/f = ${ratio.toStringAsFixed(1)}，建议微距公式';
    }

    ValidityLevel magLevel;
    String magHint;
    if (m < 0.05) {
      magLevel = ValidityLevel.good;
      magHint = '放大率 m = ${m.toStringAsFixed(4)}，标准式适用';
    } else if (m < 0.25) {
      magLevel = ValidityLevel.caution;
      magHint = '放大率 m = ${m.toStringAsFixed(3)}，过渡区';
    } else {
      magLevel = ValidityLevel.poor;
      magHint = '放大率 m = ${m.toStringAsFixed(2)}，微距式更准确';
    }

    ValidityLevel equivLevel;
    String equivHint;
    if (m < 0.1 && ratio > 5) {
      equivLevel = ValidityLevel.good;
      equivHint = '同景别等效光圈规则可靠';
    } else if (m < 0.2 && ratio > 3) {
      equivLevel = ValidityLevel.caution;
      equivHint = '等效对比仅供参考';
    } else {
      equivLevel = ValidityLevel.poor;
      equivHint = '近摄时等效规则误差较大';
    }

    return FormulaValidity(
      mode: mode,
      magnification: m,
      subjectDistanceRatio: ratio,
      focusDistanceLevel: focusLevel,
      magnificationLevel: magLevel,
      equivalenceLevel: equivLevel,
      modeDescription: modeDescription,
      focusDistanceHint: focusHint,
      magnificationHint: magHint,
      equivalenceHint: equivHint,
    );
  }
}
