import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'enterpinscreen.dart';
import 'qrblocs/qrscannerevent.dart';
import 'qrblocs/qrscannerstate.dart';
import 'qrblocs/qrscannerbloc.dart';
import 'reg_page.dart';

class QRScannerApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'JWT QR Scanner',
      theme: ThemeData.dark(), // Set dark theme
      home: QRScannerScreen(),
    );
  }
}

class QRScannerScreen extends StatefulWidget {
  @override
  _QRScannerScreenState createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  String scannedData = "Scan a QR Code";
  bool isSending = false;
  bool isProcessing = false;
  final MobileScannerController scannerController = MobileScannerController();// Prevents duplicate requests

  void _handleQRCodeScanned(BuildContext blocContext, String qrData) {
    if (qrData.isEmpty) {
      ScaffoldMessenger.of(blocContext).showSnackBar(
        SnackBar(content: Text("Invalid QR Code detected!")),
      );
      return;
    }

    print("📸 Scanned QR Code: $qrData");

    // Use the provided context to access the bloc
    BlocProvider.of<QRScannerBloc>(blocContext).add(QRScanned(qrData));

    // Update UI after scanning (optional)
    setState(() {
      scannedData = qrData;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
        create: (context) => QRScannerBloc(),
        child: BlocListener<QRScannerBloc, QRScannerState>(
            listener: (context, state) {
              if (state is QRDataScanned) {
                scannerController.stop();
                if (state.isRegistration=="register") {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => BlocProvider.value(
                    value: BlocProvider.of<QRScannerBloc>(context),
                    child: RegPage(),
                  )));
                } else if (state.isRegistration=="login") {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => BlocProvider.value(
                    value: BlocProvider.of<QRScannerBloc>(context),
                    child: EnterPinScreen(),
                  )));
                }
                else{
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("error action ${state.isRegistration}")),
                  );
                }
              }
              else if (state is QRDataSentFailure) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.error)),
                );
              }
            },
            child: Scaffold(
              backgroundColor: Color(0xFF8f94a7), // Dark background
              body: Stack(
                children: [
                  Column(
                    children: [
                      // ... your existing UI code
                      const SizedBox(height: 50),
                      Center(
                        child: Text(
                          "SpidrOx",
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFDC143C),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        height: MediaQuery.of(context).size.height * 0.45,
                        width: MediaQuery.of(context).size.width * 0.8,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Builder(
                            builder: (context) {
                              return MobileScanner(
                                controller: scannerController,
                                fit: BoxFit.cover,
                                onDetect: (capture) {
                                  for (final barcode in capture.barcodes) {
                                    final String qrData = barcode.rawValue ?? "";
                                    _handleQRCodeScanned( context, qrData);
                                  }
                                },
                              );
                            }
                          ),


                        ),
                      ),


                    ],
                  ),
                  // ... your existing draggable sheet code remains unchanged
                  DraggableScrollableSheet(
                    initialChildSize: 0.3, // Starts as a small bar
                    minChildSize: 0.1, // Minimum height (when collapsed)
                    maxChildSize: 0.5, // Maximum height (when fully expanded)
                    builder: (context, scrollController) {
                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.black87, // Dark theme
                          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                          border: Border.all(color: Colors.white, width: 1), // Border
                        ),
                        child: SingleChildScrollView(
                          controller: scrollController,
                          child: Padding(
                            padding: const EdgeInsets.all(15.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Center(
                                  child: Container(
                                    width: 40,
                                    height: 5,
                                    decoration: BoxDecoration(
                                      color: Colors.white54,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 10),
                                Text(
                                  "📌 How to Use the QR Scanner",
                                  style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white),
                                ),
                                SizedBox(height: 10),
                                _instructionItem(
                                    Icons.camera_alt, "Point the camera at a QR code."),
                                _instructionItem(Icons.qr_code_scanner,
                                    "Ensure the QR code is clearly visible."),
                                _instructionItem(Icons.wifi,
                                    "Make sure you have an active internet connection."),
                                _instructionItem(Icons.send,
                                    "Once scanned, data is sent to the server."),
                                _instructionItem(Icons.check_circle_outline,
                                    "You will get a success message when sent."),
                                SizedBox(height: 10),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            )
        )
    );

  }

  /// Widget for instruction items
  Widget _instructionItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 22),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}