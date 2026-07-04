import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Color Palette
  static const Color primary = Color(0xFFEF43FF); // Pink/Magenta
  static const Color secondary = Color(0xFF3BC2FF); // Cyan/Blue
  static const Color dark = Color(0xFF000100); // Main black text
  static const Color grey = Color(0xFF5B5B5D); // Subtitles / inactive
  static const Color lightGrey = Color(0xFFF5F6F8); // Search bar fill / background details
  static const Color white = Color(0xFFFFFFFF); // Cards / base items

  // Background Gradient Elements
  static const Color backgroundStart = Color(0xFFEBF7FF); // Top-left soft cyan
  static const Color backgroundMid = Color(0xFFFFFFFF);   // Middle white transition
  static const Color backgroundEnd = Color(0xFFFAF0FF);   // Bottom-right soft lavender/pink

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [secondary, primary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [backgroundStart, backgroundMid, backgroundEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
