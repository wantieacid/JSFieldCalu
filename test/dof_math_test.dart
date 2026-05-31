import 'package:dof_calculator/core/dof_math.dart';
import 'package:dof_calculator/core/formula_validity.dart';
import 'package:dof_calculator/core/sensor_presets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DofMath standard', () {
    test('50mm f/8 CoC 0.03 focus 5m - PhotoPills reference', () {
      const f = 50.0;
      const n = 8.0;
      const coc = 0.03;
      const s = 5.0;

      final result = DofMath.calculate(
        focalLengthMm: f,
        fNumber: n,
        cocMm: coc,
        subjectDistanceM: s,
      );

      // 精确公式：50mm f/8 CoC 0.03 对焦 5m → H≈10.47m, 近界≈3.39m
      expect(result.hyperfocalM, closeTo(10.47, 0.15));
      expect(result.nearLimitM, closeTo(3.39, 0.05));
      expect(result.farLimitM, closeTo(9.53, 0.1));
      expect(result.totalDofM, closeTo(6.14, 0.2));
      expect(result.validity.mode, FormulaMode.standard);
    });

    test('hyperfocal distance formula', () {
      final h = DofMath.hyperfocalDistanceM(
        focalLengthMm: 50,
        fNumber: 8,
        cocMm: 0.03,
      );
      expect(h, closeTo(10.467, 0.01));
    });
  });

  group('DofMath macro', () {
    test('macro DOF at 1:1 magnification', () {
      // 50mm lens at ~0.1m gives m ≈ 1
      final result = DofMath.calculate(
        focalLengthMm: 50,
        fNumber: 8,
        cocMm: 0.03,
        subjectDistanceM: 0.1,
      );

      expect(result.validity.mode, isIn([FormulaMode.macro, FormulaMode.transition]));
      expect(result.totalDofM, greaterThan(0));
      expect(result.totalDofM, lessThan(0.01)); // macro DOF in mm range
    });

    test('Lefkowitz formula direct', () {
      const m = 4.0;
      const n = 5.6;
      const coc = 0.019;
      final dof = DofMath.totalDofMacroM(
        fNumber: n,
        cocMm: coc,
        magnification: m,
      );
      // From photomacrography example ~0.066mm
      expect(dof * 1000, closeTo(0.066, 0.02));
    });
  });

  group('Equivalence', () {
    test('APS-C f/2 matches FF f/3 equivalent DOF', () {
      final match = DofMath.matchEquivalentDof(
        refFocalMm: 50,
        refFNumber: 3.0,
        refCropFactor: 1.0,
        targetCropFactor: 1.5,
        subjectDistanceM: 5,
        refCocMm: 0.03,
        targetCocMm: 0.019,
      );

      expect(match.matchedFocalMm, closeTo(75, 0.1));
      expect(match.matchedFNumber, closeTo(4.5, 0.1));
      expect(match.refEquivalentAperture, closeTo(3.0, 0.1));
      expect(match.targetEquivalentAperture, closeTo(6.75, 0.1));
    });
  });

  group('Formula validity', () {
    test('s/f=2 triggers poor focus distance level', () {
      final v = FormulaValidityEvaluator.evaluate(
        focalLengthMm: 50,
        subjectDistanceM: 0.1, // s/f = 2
      );
      expect(v.focusDistanceLevel, ValidityLevel.poor);
    });

    test('m=0.5 triggers macro mode', () {
      // s such that m = f/(s-f) = 0.5 => s = 1.5f
      final v = FormulaValidityEvaluator.evaluate(
        focalLengthMm: 50,
        subjectDistanceM: 0.075, // 75mm = 1.5 * 50mm
      );
      expect(v.mode, FormulaMode.macro);
    });

    test('normal portrait distance is standard', () {
      final v = FormulaValidityEvaluator.evaluate(
        focalLengthMm: 85,
        subjectDistanceM: 3,
      );
      expect(v.mode, FormulaMode.standard);
      expect(v.focusDistanceLevel, ValidityLevel.good);
    });
  });

  group('Sensor presets', () {
    test('full frame crop factor is 1', () {
      expect(SensorPresets.byId('full_frame').computedCropFactor, closeTo(1.0, 0.01));
    });
  });
}
