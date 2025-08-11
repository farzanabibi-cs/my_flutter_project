import 'package:flutter/material.dart';
import 'home_screen.dart';

void main() async {
  runApp(MyApp());
}

const kTeal = Colors.teal;

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomeScreen(),
      theme: ThemeData(
        primarySwatch: Colors.teal,

        // ✅ Customize text field behavior
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: kTeal,          // Cursor color
          selectionColor: kTeal[200],  // Highlight color
          selectionHandleColor: kTeal, // Circle handle
        ),
      ),
    );
  }
}
