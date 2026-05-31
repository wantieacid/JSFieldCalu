import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app.dart';
import '../../core/dof_math.dart';
import '../../providers/dof_providers.dart';

class ChartsScreen extends ConsumerWidget {
  const ChartsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setup = ref.watch(setupAProvider);
    final result = ref.watch(dofResultProvider);
    final screenHeight = MediaQuery.sizeOf(context).height;
    final chartHeight = (screenHeight * 0.28).clamp(180.0, 280.0);

    return Scaffold(
      appBar: AppBar(title: const Text('图表总览')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ChartCard(
                title: 'DOF vs 对焦距离',
                subtitle:
                    '${setup.focalLengthMm.toStringAsFixed(0)}mm · f/${setup.fNumber}',
                child: SizedBox(
                  height: chartHeight,
                  child: _DofCurveChart(setup: setup),
                ),
              ),
              const SizedBox(height: 16),
              _ChartCard(
                title: '清晰区间与超焦距',
                child: SizedBox(
                  height: chartHeight * 0.75,
                  child: _FocusRangeChart(
                    result: result,
                    focusM: setup.subjectDistanceM,
                    fmt: (m) => formatDoFRef(ref, m),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _ChartCard(
                title: '公式适用性分区',
                subtitle: '横轴 s/f · 纵轴放大率 m · 圆点=当前参数',
                child: SizedBox(
                  height: chartHeight,
                  child: _ValidityZoneChart(
                    ratio: result.validity.subjectDistanceRatio,
                    magnification: result.magnification.isFinite
                        ? result.magnification
                        : 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _ChartCard(
                title: '多画幅 DOF 对比',
                child: SizedBox(
                  height: chartHeight * 1.1,
                  child: const _MultiSensorBarChart(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.title,
    required this.child,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(subtitle!, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
            ],
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

class _DofCurveChart extends StatelessWidget {
  const _DofCurveChart({required this.setup});

  final dynamic setup;

  @override
  Widget build(BuildContext context) {
    final spots = <FlSpot>[];
    for (var i = 1; i <= 100; i++) {
      final dist = 0.5 + (i / 100) * 49.5;
      final r = DofMath.calculate(
        focalLengthMm: setup.focalLengthMm,
        fNumber: setup.fNumber,
        cocMm: setup.coc,
        subjectDistanceM: dist,
        teleconverter: setup.teleconverter,
      );
      if (r.totalDofM.isFinite && r.totalDofM > 0) {
        spots.add(FlSpot(dist, r.totalDofM));
      }
    }

    if (spots.isEmpty) {
      return const Center(child: Text('无有效数据'));
    }

    final maxY = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b);

    return LineChart(
      LineChartData(
        gridData: FlGridData(show: true, drawVerticalLine: false),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: 10,
              getTitlesWidget: (v, _) => Text(
                '${v.toInt()}m',
                style: const TextStyle(fontSize: 10),
              ),
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (v, _) => Text(
                v >= 1 ? '${v.toStringAsFixed(0)}m' : '${(v * 1000).toInt()}mm',
                style: const TextStyle(fontSize: 10),
              ),
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: true),
        minX: spots.first.x,
        maxX: spots.last.x,
        minY: 0,
        maxY: maxY * 1.1,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: AppTheme.accent,
            barWidth: 2.5,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: AppTheme.dofZone.withValues(alpha: 0.4),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (spots) => spots
                .map(
                  (s) => LineTooltipItem(
                    '${s.x.toStringAsFixed(1)}m\nDOF ${s.y.toStringAsFixed(2)}m',
                    const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}

class _FocusRangeChart extends StatelessWidget {
  const _FocusRangeChart({
    required this.result,
    required this.focusM,
    required this.fmt,
  });

  final dynamic result;
  final double focusM;
  final String Function(double) fmt;

  @override
  Widget build(BuildContext context) {
    final near = result.nearLimitM;
    final far = result.farLimitM ?? focusM * 4;
    final hyper = result.hyperfocalM;

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: 1,
        minY: 0,
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, _) {
                if (v == 0) return Text('近界\n${fmt(near)}', style: const TextStyle(fontSize: 9));
                if (v == 1) return Text('对焦\n${fmt(focusM)}', style: const TextStyle(fontSize: 9));
                if (v == 2) return Text('远界\n${result.farLimitM != null ? fmt(far) : "∞"}', style: const TextStyle(fontSize: 9));
                if (v == 3) return Text('超焦距\n${fmt(hyper)}', style: const TextStyle(fontSize: 9));
                return const SizedBox.shrink();
              },
            ),
          ),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barGroups: [
          _bar(0, AppTheme.accent.withValues(alpha: 0.5), 0.6),
          _bar(1, AppTheme.dofFocus, 1.0),
          _bar(2, AppTheme.accent.withValues(alpha: 0.5), 0.6),
          _bar(3, AppTheme.accentWarm.withValues(alpha: 0.7), 0.4),
        ],
      ),
    );
  }

  BarChartGroupData _bar(int x, Color color, double h) => BarChartGroupData(
        x: x,
        barRods: [
          BarChartRodData(
            toY: h,
            color: color,
            width: 32,
            borderRadius: BorderRadius.circular(6),
          ),
        ],
      );
}

class _ValidityZoneChart extends StatelessWidget {
  const _ValidityZoneChart({
    required this.ratio,
    required this.magnification,
  });

  final double ratio;
  final double magnification;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ValidityPainter(
        currentRatio: ratio.clamp(0, 30),
        currentMag: magnification.clamp(0, 1),
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _ValidityPainter extends CustomPainter {
  _ValidityPainter({
    required this.currentRatio,
    required this.currentMag,
  });

  final double currentRatio;
  final double currentMag;

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 36.0;
    final chartW = size.width - pad - 12;
    final chartH = size.height - pad - 12;

    void zone(Rect r, Color c) {
      canvas.drawRect(r, Paint()..color = c);
    }

    // Standard: ratio >= 10, m < 0.05
    zone(
      Rect.fromLTWH(pad, pad, chartW * (10 / 30), chartH * 0.15),
      const Color(0xFF059669).withValues(alpha: 0.25),
    );
    // Transition
    zone(
      Rect.fromLTWH(pad, pad + chartH * 0.15, chartW, chartH * 0.25),
      const Color(0xFFD97706).withValues(alpha: 0.2),
    );
    // Macro: m > 0.25 or ratio < 3
    zone(
      Rect.fromLTWH(pad, pad + chartH * 0.4, chartW * (3 / 30), chartH * 0.6),
      const Color(0xFFDC2626).withValues(alpha: 0.2),
    );

    final px = pad + (currentRatio / 30) * chartW;
    final py = pad + chartH - (currentMag / 1.0) * chartH;
    canvas.drawCircle(
      Offset(px, py),
      8,
      Paint()..color = AppTheme.accent,
    );
    canvas.drawCircle(
      Offset(px, py),
      8,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    final tp = TextPainter(
      textDirection: TextDirection.ltr,
    );
    tp.text = const TextSpan(
      text: 's/f →',
      style: TextStyle(fontSize: 11, color: Colors.black54),
    );
    tp.layout();
    tp.paint(canvas, Offset(size.width - 40, size.height - 20));

    tp.text = const TextSpan(
      text: '↑ m',
      style: TextStyle(fontSize: 11, color: Colors.black54),
    );
    tp.layout();
    tp.paint(canvas, const Offset(8, 8));
  }

  @override
  bool shouldRepaint(covariant _ValidityPainter old) =>
      old.currentRatio != currentRatio || old.currentMag != currentMag;
}

class _MultiSensorBarChart extends ConsumerWidget {
  const _MultiSensorBarChart();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rows = ref.watch(multiSensorRowsProvider);
    final finite = rows.where((r) => r.dofResult.totalDofM.isFinite).toList();
    if (finite.isEmpty) return const Center(child: Text('无数据'));

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceBetween,
        maxY: finite.last.dofResult.totalDofM * 1.15,
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 48,
              getTitlesWidget: (v, meta) {
                final i = v.toInt();
                if (i < 0 || i >= finite.length) return const SizedBox.shrink();
                final name = finite[i].sensorName;
                final short = name.length > 8 ? name.substring(0, 7) : name;
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(short, style: const TextStyle(fontSize: 9)),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 36,
              getTitlesWidget: (v, _) => Text(
                '${v.toStringAsFixed(1)}m',
                style: const TextStyle(fontSize: 9),
              ),
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: FlGridData(show: true, drawVerticalLine: false),
        borderData: FlBorderData(show: true),
        barGroups: [
          for (var i = 0; i < finite.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: finite[i].dofResult.totalDofM,
                  color: AppTheme.accent,
                  width: 16,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
