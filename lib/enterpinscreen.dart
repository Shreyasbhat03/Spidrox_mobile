import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:fp/resultpage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'qrblocs/qrscannerevent.dart';
import 'qrblocs/qrscannerstate.dart';
import 'qrblocs/qrscannerbloc.dart';

class EnterPinScreen extends StatefulWidget {
  @override
  _EnterPinScreenState createState() => _EnterPinScreenState();
}

class _EnterPinScreenState extends State<EnterPinScreen> {
  final TextEditingController pinController = TextEditingController();
  final FocusNode pinFocusNode = FocusNode();
  bool isPinValid = false;
  bool isPinFocused = false;
  String? storedPhoneNumber; // Retrieved phone number

  @override
  void initState() {
    super.initState();
    pinFocusNode.addListener(() {
      setState(() {
        isPinFocused = pinFocusNode.hasFocus;
      });
    });
    _loadPhoneNumber();
  }

  @override
  void dispose() {
    pinController.dispose();
    pinFocusNode.dispose();
    super.dispose();
  }

  /// Loads phone number from SharedPreferences
  Future<void> _loadPhoneNumber() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      storedPhoneNumber = prefs.getString('phone_number');
    });
    print("✅ Loaded Phone Number: $storedPhoneNumber");
  }

  void _validatePin() {
    setState(() {
      isPinValid = pinController.text.length == 4;
    });
  }

  /// Submits the PIN for login
  void _submitPin() {
    if (storedPhoneNumber == null || storedPhoneNumber!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("No stored phone number found!")),
      );
      return;
    }

    context.read<QRScannerBloc>().add(
      LoginUser(pin: pinController.text, storedPhoneNumber: storedPhoneNumber),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: BlocProvider.of<QRScannerBloc>(context),
      child: BlocListener<QRScannerBloc, QRScannerState>(
        listener: (context, state) {
          if (state is LoginSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Login Successful!")),
            );
            Navigator.of(context).pushReplacement(MaterialPageRoute(builder:(context)=>StatusPage(isSuccess: true, message: 'Login Successful!',))); // Navigate back after login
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

                // SpidrOx Title
                Center(
                  child: Text(
                    "SpidrOx",
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFDC143C),
                    ),
                  ),
                ),
                const SizedBox(height: 50),

                // "Enter PIN" Text
                Text(
                  "Enter Your PIN",
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 20),

                // PIN Entry Field with Dynamic Border Color
                TextField(
                  controller: pinController,
                  focusNode: pinFocusNode,
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  maxLength: 4,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: const TextStyle(color: Colors.white),
                  onChanged: (value) => _validatePin(),
                  decoration: InputDecoration(
                    labelText: "PIN",
                    labelStyle: TextStyle(color: Colors.white70),
                    counterText: "",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: isPinFocused ? Color(0xFFDC143C) : Colors.white70,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: isPinFocused ? Color(0xFFDC143C) : Colors.white70,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFDC143C), width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                // Submit Button
                ElevatedButton(
                  onPressed: isPinValid ? _submitPin : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isPinValid ? Color(0xFFDC143C) : Colors.grey,
                    padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    "Submit",
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
