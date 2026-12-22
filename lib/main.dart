import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:makc/Screens/splash_screen.dart';
import 'package:makc/Utils/app_theme.dart';
import 'package:makc/Utils/const_helper.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MakcApp());
}

class MakcApp extends StatelessWidget {
  const MakcApp({
    super.key,
    this.initialRoute = '/',
    this.initialScreenBuilder,
  });

  final String initialRoute;
  final WidgetBuilder? initialScreenBuilder;

  Widget _buildInitialScreen(BuildContext context) {
    return initialScreenBuilder?.call(context) ?? const SplashScreen();
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      navigatorKey: ConstHelper.navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'MAKC Automations',
      theme: AppTheme.lightTheme,
      initialRoute: initialRoute,
      routes: {
        '/': _buildInitialScreen,
        'home': _buildInitialScreen,
      },
      onGenerateRoute: (settings) => MaterialPageRoute(
        settings: settings,
        builder: _buildInitialScreen,
      ),
      onUnknownRoute: (settings) => MaterialPageRoute(
        settings: settings,
        builder: _buildInitialScreen,
      ),
    );
  }
}