import 'package:flutter/material.dart';
import 'package:fp/qr_scanner.dart';

class StatusPage extends StatelessWidget {
  final bool isSuccess;
  final String message;

  const StatusPage({Key? key, required this.isSuccess, required this.message}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF8f94a7), // Dark background
        body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // SpidrOx Heading in Red
                const Text(
                  "SpidrOx",
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFDC143C), // Crimson Red Color
                  ),
                ),
                const SizedBox(height: 30),

                // Success or Failure Icon
                Icon(
                  isSuccess ? Icons.check_circle : Icons.error,
                  color: isSuccess ? Colors.green : Colors.red,
                  size: 80,
                ),
                const SizedBox(height: 20),

                // Success or Failure Text
                Text(
                  isSuccess ? "Success" : "Failure",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: isSuccess ? Colors.green : Colors.red,
                  ),
                ),
                const SizedBox(height: 10),

                // Message Text
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    message,
                    style: const TextStyle(fontSize: 18, color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 20),

                // Go Back Button
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => QRScannerScreen()));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFDC143C), // Crimson Red Button
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    "Go Back",
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ],
            ),
            ),
        );
    }
}