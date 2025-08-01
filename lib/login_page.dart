import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'qr_scanner.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final LocalAuthentication auth = LocalAuthentication();
  bool isBiometricAvailable = false;

  @override
  void initState() {
    super.initState();
    _checkBiometricAvailability();
    _authenticateWithDevice();
  }

  /// Check if biometrics are available on the device
  Future<void> _checkBiometricAvailability() async {
    try {
      final available = await auth.canCheckBiometrics;
      setState(() {
        isBiometricAvailable = available;
      });
    } catch (e) {
      debugPrint("Error checking biometrics: $e");
    }
  }

  /// Authenticate using Device PIN, Pattern, Password, or Biometrics
  Future<void> _authenticateWithDevice() async {
    try {
      final authenticated = await auth.authenticate(
        localizedReason: 'Authenticate using your device credentials',
        options: const AuthenticationOptions(
          biometricOnly: false, // Allows PIN, Pattern, or Password
          stickyAuth: true,
        ),
      );

      if (authenticated) {
        _navigateToHomePage();
      } else {
        _showErrorDialog("Authentication Failed. Try Again.");
      }
    } catch (e) {
      debugPrint("Authentication failed: $e");
      _showErrorDialog("Device authentication is unavailable.");
    }
  }

  /// Navigate to QR Scanner screen
  void _navigateToHomePage() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => QRScannerScreen()),
    );
  }

  /// Show error message dialog
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Error"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF8f94a7), // Dark background
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 80),
            Center(
              child: Text(
                "SpidrOx",
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFDC143C),
                ),
              ),
            ),
            const SizedBox(height: 60),
            Padding(
              padding: const EdgeInsets.only(top: 20),
              child: Column(
                children: [
                  IconButton(
                    onPressed: _authenticateWithDevice,
                    icon: const Icon(Icons.lock, size: 40, color: Colors.white),
                    tooltip: "Use Device PIN or Biometrics",
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Use Device PIN or Biometrics",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}