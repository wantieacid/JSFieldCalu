import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dof_calculator/main.dart';

void main() {
  testWidgets('App loads calculator tab', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const ProviderScope(child: DofCalculatorApp()));
    await tester.pumpAndSettle();

    expect(find.text('拍摄参数'), findsOneWidget);
    expect(find.text('计算结果'), findsOneWidget);
  });
}
