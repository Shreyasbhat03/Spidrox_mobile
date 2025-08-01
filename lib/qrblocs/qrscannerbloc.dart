import 'dart:convert';
import 'package:bloc/bloc.dart';
import 'package:rxdart/rxdart.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'qrscannerevent.dart';
import 'qrscannerstate.dart';

class QRScannerBloc extends Bloc<QRScannerEvent, QRScannerState> {
  final String _baseUrl =
      "http://192.168.1.90:8081"; // Update this with your actual API URL

  // Subject to accept raw JSON QR data.
  final BehaviorSubject<String> _rawDataSubject = BehaviorSubject<String>();

  // Parsed stream converts raw JSON string to a Map.
  late final Stream<Map<String, dynamic>> _parsedDataStream =
  _rawDataSubject.map((rawData) => jsonDecode(rawData) as Map<String, dynamic>);

  // Variables to store parsed values.
  String? jwt;
  String? action;
  String? url;

  QRScannerBloc() : super(QRInitial()) {
    // Load persisted QR data (if any) from SharedPreferences.

    _parsedDataStream.listen((data) async {
      jwt = data['jwt'] as String?;
      action = data['action'] as String?;
      url = data['url'] as String?;

      if (jwt == null ||
          jwt!.isEmpty ||
          !(action!.toLowerCase() == "register" || action!.toLowerCase() == "login") ||
          url == null ||
          url!.isEmpty) {
        emit(QRDataSentFailure("Invalid QR Code: Missing or invalid required fields"));
        return;
      }  });

    // Listen to parsed QR data stream.


    // When a QRScanned event is received, add its raw data to the subject.
    on<QRScanned>((event, emit) async {

        // Persist the scanned data using SharedPreferences.
      _loadQrDataFromPrefs();
      _rawDataSubject.add(event.qrData);
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString("jwt", jwt!);
      await prefs.setString("url", url!);
      await prefs.setString("action", action!);



      String isRegistration = action!.toLowerCase();
      print(" isRegistration: $isRegistration");
      emit(QRDataScanned(isRegistration: isRegistration));
    });

    // Handle user registration.
    on<RegisterUser>((event, emit) async {
      emit(QRDataSending());

      // Ensure jwt is available; if not, try loading it from SharedPreferences.
      if (jwt == null || jwt!.isEmpty) {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        jwt = prefs.getString("jwt");
      }
      if (jwt == null || jwt!.isEmpty) {
        emit(QRDataSentFailure("JWT not found. Please scan QR code again."));
        return;
      }

      final Map<String, dynamic> requestData = {
        "jwt": jwt,
        "phone": event.phoneNumber,
        "pin": event.pin,
        "action":"register"
      };
      print("Register request: $requestData");

      final response = await _sendDataToServer(requestData);
      if (response) {
        emit(RegistrationSuccess());
      } else {
        emit(QRDataSentFailure("Failed to register user"));
      }
    });

    // Handle user login.
    on<LoginUser>((event, emit) async {
      emit(QRDataSending());

      if (jwt == null || jwt!.isEmpty) {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        jwt = prefs.getString("jwt");
      }
      if (jwt == null || jwt!.isEmpty) {
        emit(QRDataSentFailure("JWT not found. Please scan QR code again."));
        return;
      }

      final Map<String, dynamic> requestData = {
        "jwt": jwt,
        "phone": event.storedPhoneNumber ?? "DEVICE_PHONE_NUMBER",
        "pin": event.pin,
        "action":"login"
      };
      print("Login request: $requestData");

      final response = await _sendDataToServer(requestData);
      if (response) {
        emit(LoginSuccess());
      } else {
        emit(QRDataSentFailure("Failed to log in user"));
      }
    });
  }

  // Load stored QR data (jwt, url, action) from SharedPreferences.
  Future<void> _loadQrDataFromPrefs() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? storedJwt = prefs.getString("jwt");
    String? storedUrl = prefs.getString("url");
    if (storedJwt != null &&
        storedJwt.isNotEmpty &&
        storedUrl != null &&
        storedUrl.isNotEmpty) {
      jwt = storedJwt;
      url = storedUrl;

    }
  }
  Future<void> _clearQrData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove("jwt");
    await prefs.remove("url");
    // Also clear internal variables if needed.
    jwt = null;
    url = null;
print("jwt removed $jwt");
  }


  // Function to send data to the server.
  Future<bool> _sendDataToServer(Map<String, dynamic> data) async {

    print("URL: $_baseUrl/$url");
    _clearQrData();


    try {
      String jsonString = jsonEncode(data).toString();
      print("jsonString: $jsonString");
      String base64EncodedData = base64Encode(utf8.encode(jsonString));
     print("base64EncodedData: $base64EncodedData");
      final response = await http.post(
        Uri.parse("$_baseUrl/$url"),
        headers: {"Content-Type": "text/plain"}, // Sending as plain text
        body: base64EncodedData, // ✅ Sending Base64-encoded JSON string
      );
      print("Response: ${response.body}");
      return response.statusCode == 200;

    } catch (e) {
      print("Error sending data: $e");
      return false;
    }
  }

  @override
  Future<void> close() {
    _rawDataSubject.close();
    return super.close();
  }
}
