import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants.dart';
import '../core/theme.dart';
import 'camera_screen.dart';

class DisclaimerScreen extends StatelessWidget {
  const DisclaimerScreen({super.key});

  Future<void> _acceptDisclaimer(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.disclaimerAcceptedKey, true);
    if (context.mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const CameraScreen()),
      );
    }
  }

  void _declineDisclaimer() {
    SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.warning_amber_rounded, color: AppTheme.neonPink, size: 80),
            const SizedBox(height: 24),
            Text(
              "LEGAL DISCLAIMER",
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.neonCyan),
                color: AppTheme.surface,
              ),
              child: const Text(
                "This app records photos and videos locally on your device. "
                "The user is responsible for compliance with local surveillance laws.\n\n"
                "SYSTEM ACCESS AUTHORIZATION REQUIRED.",
                textAlign: TextAlign.center,
                style: TextStyle(height: 1.5),
              ),
            ),
            const SizedBox(height: 48),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                OutlinedButton(
                  onPressed: _declineDisclaimer,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.neonPink,
                    side: const BorderSide(color: AppTheme.neonPink),
                  ),
                  child: const Text("DECLINE"),
                ),
                ElevatedButton(
                  onPressed: () => _acceptDisclaimer(context),
                  child: const Text("ACCEPT"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
