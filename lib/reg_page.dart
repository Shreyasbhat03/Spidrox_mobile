import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:fp/resultpage.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'qrblocs/qrscannerevent.dart';
import 'qrblocs/qrscannerstate.dart';
import 'qrblocs/qrscannerbloc.dart';

class RegPage extends StatefulWidget {
  @override
  _RegPageState createState() => _RegPageState();
}

class _RegPageState extends State<RegPage> {
  final TextEditingController pinController = TextEditingController();
  final TextEditingController confirmPinController = TextEditingController();
  String fullPhoneNumber = "";
  bool pinsMatch = true; // Tracks if PINs match

  void _validatePins() {
    setState(() {
      pinsMatch = pinController.text == confirmPinController.text;
    });
  }

  Future<void> _savePhoneNumber(String phoneNumber) async {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('phone_number', phoneNumber);
        print("✅ Phone number saved: $phoneNumber");
      } catch (e) {
        print("❌ Error saving phone number: $e");
      }
    });
  }

  /// Submits Registration Data
  void _submitRegistration() {
    _savePhoneNumber(fullPhoneNumber); // Save phone before submitting

    context.read<QRScannerBloc>().add(
      RegisterUser(
        phoneNumber: fullPhoneNumber,
        pin: pinController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<QRScannerBloc, QRScannerState>(
      listener: (context, state) {
        if (state is RegistrationSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Registration Successful!")),
          );
          Navigator.of(context).pushReplacement(MaterialPageRoute(builder:(context)=>StatusPage(isSuccess: true, message: 'Registration Successful!',))); // Navigate back after successful registration
        } else if (state is QRDataSentFailure) {
          Navigator.of(context).pushReplacement(MaterialPageRoute(builder:(context)=>StatusPage(isSuccess: false, message: state.error,)));
        }
      },
      child: Scaffold(
        backgroundColor: Color(0xFF8f94a7), // Dark background
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 50),
              Center(
                child: Text(
                  "SpidrOx",
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFDC143C), // Red color
                  ),
                ),
              ),
              const SizedBox(height: 35),

              // Phone Number Field
              IntlPhoneField(
                decoration: InputDecoration(
                  labelText: "Phone Number",
                  labelStyle: const TextStyle(color: Colors.white70),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Colors.white),
                  ),
                ),
                style: const TextStyle(color: Colors.white),
                initialCountryCode: 'US',
                onChanged: (phone) {
                  setState(() {
                    fullPhoneNumber = phone.completeNumber;
                    fullPhoneNumber = fullPhoneNumber.replaceAll(RegExp(r'\D'), '');
                  });
                },
              ),
              const SizedBox(height: 20),

              // Enter PIN
              TextField(
                controller: pinController,
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 4,
                style: const TextStyle(color: Colors.white),
                onChanged: (value) => _validatePins(),
                decoration: InputDecoration(
                  labelText: "Enter PIN",
                  labelStyle: const TextStyle(color: Colors.white70),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Confirm PIN
              TextField(
                controller: confirmPinController,
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 4,
                style: const TextStyle(color: Colors.white),
                onChanged: (value) => _validatePins(),
                decoration: InputDecoration(
                  labelText: "Re-enter PIN",
                  labelStyle: const TextStyle(color: Colors.white70),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  errorText: pinsMatch ? null : "PINs do not match!",
                ),
              ),
              const SizedBox(height: 30),

              // Submit Button
              ElevatedButton(
                onPressed: (pinsMatch && pinController.text.length == 4)
                    ? _submitRegistration
                    : null, // Disable if invalid
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFDC143C),
                  padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 50),
                ),
                child: const Text("Submit", style: TextStyle(color: Colors.white, fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
