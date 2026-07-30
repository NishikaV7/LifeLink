// ========================================
// LIFELINK - DESIGN TOKENS
// Reference Document for Design System
// ========================================

/// This file serves as a reference for maintaining
/// consistent design across the LifeLink app.
/// Use these tokens when creating new components.

class DesignTokens {
  // ========== COLOR PALETTE ==========
  static const Map<String, dynamic> colors = {
    'primary': {
      'red': '#E63946',
      'redDark': '#D62828',
      'redLight': '#F48C91',
    },
    'neutral': {
      'white': '#FFFFFF',
      'background': '#F8F9FA',
      'textPrimary': '#2B2D42',
      'textSecondary': '#8D99AE',
      'border': '#E8E8E8',
    },
    'semantic': {
      'success': '#06D6A0',
      'warning': '#FFB703',
      'error': '#EF476F',
      'info': '#118AB2',
    },
  };

  // ========== TYPOGRAPHY ==========
  static const Map<String, dynamic> typography = {
    'fontFamily': 'Poppins',
    'sizes': {
      'h1': 32.0,
      'h2': 24.0,
      'h3': 20.0,
      'h4': 18.0,
      'body': 16.0,
      'caption': 14.0,
      'small': 12.0,
    },
    'weights': {
      'light': 300,
      'regular': 400,
      'medium': 500,
      'semibold': 600,
      'bold': 700,
    },
    'lineHeights': {
      'tight': 1.2,
      'normal': 1.5,
      'relaxed': 1.8,
    },
  };

  // ========== SPACING SCALE ==========
  static const Map<String, double> spacing = {
    'xs': 4,
    'sm': 8,
    'md': 12,
    'lg': 16,
    'xl': 24,
    'xxl': 32,
    'xxxl': 40,
    'xxxxl': 48,
  };

  // ========== BORDER RADIUS ==========
  static const Map<String, double> borderRadius = {
    'sm': 8,
    'md': 12,
    'lg': 16,
    'xl': 20,
    'xxl': 24,
    'full': 9999,
  };

  // ========== ELEVATION/SHADOWS ==========
  static const Map<String, List<double>> shadows = {
    // [offsetX, offsetY, blurRadius, opacity]
    'none': [0, 0, 0, 0],
    'sm': [0, 2, 4, 0.05],
    'md': [0, 4, 10, 0.05],
    'lg': [0, 8, 20, 0.08],
    'xl': [0, 12, 30, 0.10],
    'button': [0, 4, 12, 0.3],
  };

  // ========== COMPONENT SPECIFICATIONS ==========
  
  /// Primary Button Specs
  static const Map<String, dynamic> buttonPrimary = {
    'height': 56.0,
    'borderRadius': 12.0,
    'paddingHorizontal': 32.0,
    'paddingVertical': 16.0,
    'fontSize': 16.0,
    'fontWeight': 600,
  };

  /// Text Field Specs
  static const Map<String, dynamic> textField = {
    'height': 56.0,
    'borderRadius': 12.0,
    'paddingHorizontal': 20.0,
    'paddingVertical': 16.0,
    'fontSize': 16.0,
    'borderWidth': 1.0,
    'focusBorderWidth': 2.0,
  };

  /// Card Specs
  static const Map<String, dynamic> card = {
    'borderRadius': 16.0,
    'padding': 20.0,
    'elevation': 2.0,
  };

  /// Blood Type Selector Specs
  static const Map<String, dynamic> bloodTypeButton = {
    'size': 60.0,
    'borderRadius': 12.0,
    'fontSize': 18.0,
    'borderWidth': 2.0,
    'gap': 12.0,
  };

  // ========== ANIMATION DURATIONS ==========
  static const Map<String, int> animationDuration = {
    'fast': 150,
    'normal': 300,
    'slow': 500,
  };

  // ========== BREAKPOINTS ==========
  static const Map<String, double> breakpoints = {
    'mobile': 375,
    'tablet': 768,
    'desktop': 1024,
  };
}