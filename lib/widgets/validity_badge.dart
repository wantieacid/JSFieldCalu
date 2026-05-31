import 'package:flutter/material.dart';

import '../app.dart';
import '../core/formula_validity.dart';

class ValidityBadge extends StatelessWidget {
  const ValidityBadge({
    super.key,
    required this.level,
    required this.label,
  });

  final ValidityLevel level;
  final String label;

  Color get _color => switch (level) {
        ValidityLevel.good => const Color(0xFF059669),
        ValidityLevel.caution => const Color(0xFFD97706),
        ValidityLevel.poor => const Color(0xFFDC2626),
      };

  String get _text => switch (level) {
        ValidityLevel.good => '适用',
        ValidityLevel.caution => '注意',
        ValidityLevel.poor => '不适用',
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 8, color: _color),
          const SizedBox(width: 6),
          Text(
            '$label · $_text',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _color,
            ),
          ),
        ],
      ),
    );
  }
}

class ValidityPanel extends StatelessWidget {
  const ValidityPanel({super.key, required this.validity});

  final FormulaValidity validity;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        Chip(
          label: Text(validity.modeDescription),
          backgroundColor: AppTheme.accent.withValues(alpha: 0.12),
          side: BorderSide(color: AppTheme.accent.withValues(alpha: 0.3)),
        ),
        ValidityBadge(
          level: validity.focusDistanceLevel,
          label: '对焦距离',
        ),
        ValidityBadge(
          level: validity.magnificationLevel,
          label: '放大率',
        ),
        ValidityBadge(
          level: validity.equivalenceLevel,
          label: '同景别等效',
        ),
      ],
    );
  }
}
