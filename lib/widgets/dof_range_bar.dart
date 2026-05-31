import 'package:flutter/material.dart';

import '../app.dart';

class DofRangeBar extends StatelessWidget {
  const DofRangeBar({
    super.key,
    required this.nearM,
    required this.focusM,
    required this.farM,
    required this.formatDistance,
    this.onFocusChanged,
    this.minM = 0.3,
    this.maxM = 50,
  });

  final double nearM;
  final double focusM;
  final double? farM;
  final String Function(double) formatDistance;
  final ValueChanged<double>? onFocusChanged;
  final double minM;
  final double maxM;

  @override
  Widget build(BuildContext context) {
    final far = farM ?? maxM;
    final rangeMax = (far * 1.2).clamp(maxM * 0.5, maxM);

    double pct(double d) => ((d - minM) / (rangeMax - minM)).clamp(0.0, 1.0);

    final nearPct = pct(nearM);
    final focusPct = pct(focusM);
    final farPct = pct(far.clamp(minM, rangeMax));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '清晰区间',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                Positioned(
                  left: nearPct * w,
                  width: (farPct - nearPct).clamp(0.02, 1.0) * w,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.dofZone,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.accent, width: 1.5),
                    ),
                  ),
                ),
                Positioned(
                  left: focusPct * w - 1,
                  top: -4,
                  bottom: -4,
                  child: Container(
                    width: 3,
                    decoration: BoxDecoration(
                      color: AppTheme.dofFocus,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _label('近界', formatDistance(nearM)),
            _label('对焦', formatDistance(focusM), bold: true),
            _label('远界', farM != null ? formatDistance(farM!) : '∞'),
          ],
        ),
        if (onFocusChanged != null) ...[
          const SizedBox(height: 8),
          Slider(
            value: focusM.clamp(minM, maxM * 0.95),
            min: minM,
            max: maxM * 0.95,
            onChanged: onFocusChanged,
          ),
        ],
      ],
    );
  }

  Widget _label(String title, String value, {bool bold = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: bold ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
