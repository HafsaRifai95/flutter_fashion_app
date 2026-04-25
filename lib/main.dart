import 'package:flutter/material.dart';
import 'login_page.dart';

void main() {
  runApp(VelouraApp());
}

class VelouraApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Veloura',
      theme: ThemeData(
        fontFamily: 'Arial',
        scaffoldBackgroundColor: Color(0xFFF5F5F5), // your app color
      ),
      home: LoginPage(),
    );
  }
}
