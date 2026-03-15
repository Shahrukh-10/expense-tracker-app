import 'package:flutter/material.dart';

/// Premium Liquid Morphism Color Palette
/// Apple Card + Cred + Revolut inspired design system
class AppColors {
  AppColors._();

  // ═══════════════════════════════════════════════════════════════════════════
  // PRIMARY GRADIENTS
  // ═══════════════════════════════════════════════════════════════════════════
  
  /// Primary gradient - Purple/Indigo blend
  static const List<Color> primaryGradient = [
    Color(0xFF667EEA),
    Color(0xFF764BA2),
  ];
  
  /// Success gradient - Emerald tones
  static const List<Color> successGradient = [
    Color(0xFF10B981),
    Color(0xFF059669),
  ];
  
  /// Danger gradient - Red tones
  static const List<Color> dangerGradient = [
    Color(0xFFEF4444),
    Color(0xFFDC2626),
  ];
  
  /// Warning gradient - Amber tones
  static const List<Color> warningGradient = [
    Color(0xFFF59E0B),
    Color(0xFFD97706),
  ];
  
  /// Info gradient - Blue tones
  static const List<Color> infoGradient = [
    Color(0xFF3B82F6),
    Color(0xFF2563EB),
  ];
  
  /// Premium gradient - Gold/Purple blend
  static const List<Color> premiumGradient = [
    Color(0xFFFFD700),
    Color(0xFFFF6B6B),
    Color(0xFF764BA2),
  ];
  
  /// Accent gradient - Pink/Cyan blend
  static const List<Color> accentGradient = [
    Color(0xFFEC4899),
    Color(0xFF8B5CF6),
    Color(0xFF06B6D4),
  ];

  // ═══════════════════════════════════════════════════════════════════════════
  // DARK THEME COLORS
  // ═══════════════════════════════════════════════════════════════════════════
  
  /// Deep space background
  static const Color darkBackground = Color(0xFF0A0A1A);
  
  /// Card base surface
  static const Color darkSurface = Color(0xFF12121F);
  
  /// Elevated surface
  static const Color darkSurfaceVariant = Color(0xFF1A1A2E);
  
  /// Highest elevation
  static const Color darkSurfaceElevated = Color(0xFF252540);
  
  /// Glass effect background
  static Color darkGlass = Colors.white.withOpacity(0.08);
  
  /// Glass border color
  static Color darkGlassBorder = Colors.white.withOpacity(0.15);
  
  /// Glass highlight
  static Color darkGlassHighlight = Colors.white.withOpacity(0.25);
  
  /// Primary text
  static const Color darkTextPrimary = Color(0xFFF1F5F9);
  
  /// Secondary text
  static const Color darkTextSecondary = Color(0xFFCBD5E1);
  
  /// Tertiary text
  static const Color darkTextTertiary = Color(0xFF64748B);
  
  /// Muted text
  static Color darkTextMuted = Colors.white.withOpacity(0.38);

  // ═══════════════════════════════════════════════════════════════════════════
  // LIGHT THEME COLORS
  // ═══════════════════════════════════════════════════════════════════════════
  
  /// Light background
  static const Color lightBackground = Color(0xFFF5F7FF);
  
  /// Light surface
  static const Color lightSurface = Colors.white;
  
  /// Light surface variant
  static const Color lightSurfaceVariant = Color(0xFFF8FAFC);
  
  /// Light elevated surface
  static const Color lightSurfaceElevated = Color(0xFFFFFFFF);
  
  /// Light glass effect
  static Color lightGlass = Colors.white.withOpacity(0.7);
  
  /// Light glass border - more visible in light mode
  static Color lightGlassBorder = Colors.black.withOpacity(0.05);
  
  /// Light glass highlight
  static Color lightGlassHighlight = Colors.white;
  
  /// Light primary text
  static const Color lightTextPrimary = Color(0xFF1E293B);
  
  /// Light secondary text
  static const Color lightTextSecondary = Color(0xFF475569);
  
  /// Light tertiary text
  static const Color lightTextTertiary = Color(0xFF64748B);
  
  /// Light muted text
  static const Color lightTextMuted = Color(0xFF94A3B8);

  // ═══════════════════════════════════════════════════════════════════════════
  // ACCENT COLORS
  // ═══════════════════════════════════════════════════════════════════════════
  
  /// Primary accent
  static const Color primary = Color(0xFF667EEA);
  
  /// Secondary accent
  static const Color secondary = Color(0xFF764BA2);
  
  /// Success color
  static const Color success = Color(0xFF10B981);
  
  /// Danger color
  static const Color danger = Color(0xFFEF4444);
  
  /// Warning color
  static const Color warning = Color(0xFFF59E0B);
  
  /// Info color
  static const Color info = Color(0xFF3B82F6);
  
  /// Pink accent
  static const Color pink = Color(0xFFEC4899);
  
  /// Cyan accent
  static const Color cyan = Color(0xFF06B6D4);
  
  /// Purple accent
  static const Color purple = Color(0xFF8B5CF6);
  
  /// Lime accent
  static const Color lime = Color(0xFF84CC16);

  // ═══════════════════════════════════════════════════════════════════════════
  // GLOW COLORS
  // ═══════════════════════════════════════════════════════════════════════════
  
  /// Primary glow
  static Color primaryGlow = primary.withOpacity(0.4);
  
  /// Success glow
  static Color successGlow = success.withOpacity(0.4);
  
  /// Danger glow
  static Color dangerGlow = danger.withOpacity(0.4);
  
  /// Warning glow
  static Color warningGlow = warning.withOpacity(0.4);
  
  /// Info glow
  static Color infoGlow = info.withOpacity(0.4);

  // ═══════════════════════════════════════════════════════════════════════════
  // BANK COLORS
  // ═══════════════════════════════════════════════════════════════════════════
  
  static const Color iciciBank = Color(0xFFFF6B00);
  static const Color hdfcBank = Color(0xFF004C8F);
  static const Color sbiBank = Color(0xFF2196F3);
  static const Color axisBank = Color(0xFF97144D);
  static const Color pnbBank = Color(0xFFE31837);
  static const Color kotakBank = Color(0xFFED1C24);
  static const Color yesBank = Color(0xFF0066B3);
  static const Color indusindBank = Color(0xFF6E2B89);

  /// Get bank color by name
  static Color getBankColor(String bankName) {
    switch (bankName.toUpperCase()) {
      case 'ICICI':
        return iciciBank;
      case 'HDFC':
        return hdfcBank;
      case 'SBI':
        return sbiBank;
      case 'AXIS':
        return axisBank;
      case 'PNB':
        return pnbBank;
      case 'KOTAK':
        return kotakBank;
      case 'YES':
        return yesBank;
      case 'INDUSIND':
        return indusindBank;
      default:
        return primary;
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // CATEGORY COLORS
  // ═══════════════════════════════════════════════════════════════════════════
  
  static const Map<String, Color> categoryColors = {
    'food': Color(0xFFFF6B6B),
    'transport': Color(0xFF4ECDC4),
    'shopping': Color(0xFFFFE66D),
    'entertainment': Color(0xFFA855F7),
    'bills': Color(0xFF3B82F6),
    'medical': Color(0xFFEF4444),
    'education': Color(0xFF6366F1),
    'transfer': Color(0xFF06B6D4),
    'investment': Color(0xFF10B981),
    'groceries': Color(0xFF84CC16),
    'travel': Color(0xFFF59E0B),
    'salary': Color(0xFF22C55E),
    'other': Color(0xFF64748B),
  };

  /// Get category color
  static Color getCategoryColor(String category) {
    final key = category.toLowerCase();
    return categoryColors[key] ?? const Color(0xFF64748B);
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // HELPER METHODS
  // ═══════════════════════════════════════════════════════════════════════════
  
  /// Get color with opacity for dark mode
  static Color withDarkOpacity(Color color, double opacity) {
    return color.withOpacity(opacity);
  }
  
  /// Get color with opacity for light mode
  static Color withLightOpacity(Color color, double opacity) {
    return color.withOpacity(opacity * 0.7); // Lighter opacities for light mode
  }
  
  /// Blend two colors
  static Color blend(Color color1, Color color2, double ratio) {
    return Color.lerp(color1, color2, ratio) ?? color1;
  }
  
  /// Get gradient for amount display
  static List<Color> getAmountGradient(bool isPositive) {
    return isPositive ? successGradient : dangerGradient;
  }
}
