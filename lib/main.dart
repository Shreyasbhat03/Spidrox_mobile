import 'package:flutter/material.dart';
import 'login_page.dart';
import 'reg_page.dart';
import 'enterpinscreen.dart';
import 'qr_scanner.dart';

void main() {
  runApp(SangamaUnlockApp());
}

class SangamaUnlockApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: LoginPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}