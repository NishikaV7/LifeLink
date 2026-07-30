// ========================================
// LIFELINK - APP THEME
// ========================================

import 'package:flutter/material.dart';

class AppTheme {
  // ========== COLOR PALETTE ==========
  static const Color primaryRed = Color(0xFFE63946);
  static const Color secondaryRed = Color(0xFFD62828);
  static const Color lightRed = Color(0xFFF48C91);
  static const Color backgroundColor = Color(0xFFF8F9FA);
  static const Color whiteColor = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF2B2D42);
  static const Color textSecondary = Color(0xFF8D99AE);
  static const Color successGreen = Color(0xFF06D6A0);
  static const Color warningOrange = Color(0xFFFFB703);

  // ========== THEME DATA ==========
  static ThemeData lightTheme = ThemeData(
    primaryColor: primaryRed,
    scaffoldBackgroundColor: backgroundColor,
    fontFamily: 'Poppins',
    
    // ========== APP BAR THEME ==========
    appBarTheme: const AppBarTheme(
      backgroundColor: whiteColor,
      elevation: 0,
      iconTheme: IconThemeData(color: textPrimary),
      titleTextStyle: TextStyle(
        color: textPrimary,
        fontSize: 20,
        fontWeight: FontWeight.w600,
       // fontFamily: 'Poppins',
      ),
    ),
    
    // ========== ELEVATED BUTTON THEME ==========
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryRed,
        foregroundColor: whiteColor,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    
    // ========== INPUT DECORATION THEME ==========
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: whiteColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE8E8E8)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primaryRed, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red),
      ),
      hintStyle: const TextStyle(color: textSecondary),
    ),
    
    // ========== CARD THEME ========== (FIXED)
    cardTheme: CardThemeData(  // Changed from CardTheme to CardThemeData
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      color: whiteColor,
    ),
  );
}