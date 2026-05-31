import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'features/home/home_screen.dart';
import 'providers/dof_providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: DofCalculatorApp()));
}

class DofCalculatorApp extends ConsumerWidget {
  const DofCalculatorApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(sharedPreferencesProvider, (_, __) {});

    return MaterialApp(
      title: '景深计算器',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const HomeScreen(),
    );
  }
}
