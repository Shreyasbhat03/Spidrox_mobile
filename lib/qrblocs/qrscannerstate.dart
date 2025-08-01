import 'package:equatable/equatable.dart';

abstract class QRScannerState extends Equatable {
  const QRScannerState();
  @override
  List<Object> get props => [];
}

// Initial state
class QRInitial extends QRScannerState {}

// State when data is being processed
class QRDataSending extends QRScannerState {}

// State when QR is successfully scanned and registration is needed
class QRDataScanned extends QRScannerState {
  final String isRegistration;
  const QRDataScanned({required this.isRegistration,});
  @override
  List<Object> get props => [isRegistration];
}

// State when registration is successful
class RegistrationSuccess extends QRScannerState {}

// State when login is successful
class LoginSuccess extends QRScannerState {}

// State when data submission fails
class QRDataSentFailure extends QRScannerState {
  final String error;
  const QRDataSentFailure(this.error);
  @override
  List<Object> get props => [error];
}
