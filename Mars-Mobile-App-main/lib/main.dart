import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'scroll_pages.dart';

Color primaryColor = const Color(0xFFF3E6C3);
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mars App',
      theme: ThemeData(
        primarySwatch: MaterialColor(primaryColor.value, <int, Color>{
          50: primaryColor,
          100: primaryColor,
          200: primaryColor,
          300: primaryColor,
          400: primaryColor,
          500: primaryColor,
          600: primaryColor,
          700: primaryColor,
          800: primaryColor,
          900: primaryColor,
        }),
        fontFamily: GoogleFonts.syne().fontFamily,
        textTheme: TextTheme(
          displayLarge: GoogleFonts.syne(

            textStyle: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          bodyLarge: GoogleFonts.syne(

            textStyle: const TextStyle(fontSize: 16, color: Colors.white),
          ),
          labelLarge: GoogleFonts.syne(

            textStyle: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          displayMedium: GoogleFonts.syne(

            textStyle: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
      home: ScrollPages(),
    );
  }
}
