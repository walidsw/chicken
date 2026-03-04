import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/theme.dart';
import 'core/constants.dart';
import 'providers/camera_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/disclaimer_screen.dart';
import 'screens/camera_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final prefs = await SharedPreferences.getInstance();
  final bool disclaimerAccepted = prefs.getBool(AppConstants.disclaimerAcceptedKey) ?? false;

  // Pre-load the saved theme
  final themeProvider = ThemeProvider();
  await themeProvider.loadSavedTheme();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CameraProvider()),
        ChangeNotifierProvider.value(value: themeProvider),
      ],
      child: SurveillanceApp(disclaimerAccepted: disclaimerAccepted),
    ),
  );
}

class SurveillanceApp extends StatelessWidget {
  final bool disclaimerAccepted;

  const SurveillanceApp({super.key, required this.disclaimerAccepted});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: disclaimerAccepted ? const CameraScreen() : const DisclaimerScreen(),
    );
  }
}
