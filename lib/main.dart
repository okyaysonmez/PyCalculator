import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'theme/ios_calculator_theme.dart';
import 'ui/calculator_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait mode so the app stays in clean basic calculator mode
  // (no landscape scientific view).
  await SystemChrome.setPreferredOrientations(const <DeviceOrientation>[
    DeviceOrientation.portraitUp,
  ]);

  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);

  runApp(const PyCalculatorApp());
}

class PyCalculatorApp extends StatelessWidget {
  const PyCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simple PyCalculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: IosCalculatorTheme.background,
        colorScheme: const ColorScheme.dark(
          surface: IosCalculatorTheme.background,
          primary: IosCalculatorTheme.operatorButton,
        ),
        useMaterial3: true,
      ),
      home: const CalculatorScreen(),
    );
  }
}
