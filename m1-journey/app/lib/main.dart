import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme/theme.dart';
import 'screens/onboarding.dart';
import 'l10n.dart';
import 'mock/m1_api.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  hindiFlag = () => hindi.value;
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const M1DemoApp());
}

class M1DemoApp extends StatelessWidget {
  const M1DemoApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Spice M1 Demo',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const WelcomeScreen(),
    );
  }
}
