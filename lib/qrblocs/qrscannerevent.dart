import 'package:equatable/equatable.dart';

abstract class QRScannerEvent extends Equatable {
  const QRScannerEvent();
  @override
  List<Object> get props => [];
}

// Event when QR is scanned
class QRScanned extends QRScannerEvent {
  final String qrData;
  const QRScanned(this.qrData);
  @override
  List<Object> get props => [qrData];
}

// Event when user submits registration details
class RegisterUser extends QRScannerEvent {
  final String phoneNumber;
  final String pin;
  const RegisterUser({required this.phoneNumber, required this.pin});
  @override
  List<Object> get props => [phoneNumber, pin];
}

// Event when user submits login details
class LoginUser extends QRScannerEvent {
  final String pin;
  final String? storedPhoneNumber; // Retrieved from device or storage
  const LoginUser({required this.pin, this.storedPhoneNumber});
  @override
  List<Object> get props => [pin, storedPhoneNumber ?? ''];
}

// Event when data is sent to the server
class QRDataSent extends QRScannerEvent {}
