import 'package:flutter/material.dart';

class ThemeController extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.dark;

  ThemeMode get mode => _mode;
  bool get isDark => _mode == ThemeMode.dark;

  void toggle() {
    _mode = isDark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  void setMode(ThemeMode mode) {
    if (_mode == mode) return;
    _mode = mode;
    notifyListeners();
  }
}

class FigmaPalette {
  final Color scaffoldBg;
  final Color cardBg;
  final Color innerCardBg;
  final Color navBg;
  final Color border;
  final Color borderSubtle;
  final Color accent;
  final Color accentSoftBg;
  final Color accentBorder;
  final Color onAccent;
  final Color secondaryAccent;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color textSubtle;
  final Color buttonSurface;
  final Color danger;
  final Color warning;

  // Plan tier colors
  final Color pulseAccent;
  final Color pulseGradientEnd;
  final Color pulseBorder;
  final Color onPulse;

  final Color vortexAccent;
  final Color vortexGradientEnd;
  final Color vortexBorder;
  final Color onVortex;

  final Color apexAccent;
  final Color apexGradientEnd;
  final Color apexBorder;
  final Color onApex;

  const FigmaPalette({
    required this.scaffoldBg,
    required this.cardBg,
    required this.innerCardBg,
    required this.navBg,
    required this.border,
    required this.borderSubtle,
    required this.accent,
    required this.accentSoftBg,
    required this.accentBorder,
    required this.onAccent,
    required this.secondaryAccent,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textSubtle,
    required this.buttonSurface,
    required this.danger,
    required this.warning,
    required this.pulseAccent,
    required this.pulseGradientEnd,
    required this.pulseBorder,
    required this.onPulse,
    required this.vortexAccent,
    required this.vortexGradientEnd,
    required this.vortexBorder,
    required this.onVortex,
    required this.apexAccent,
    required this.apexGradientEnd,
    required this.apexBorder,
    required this.onApex,
  });

  static const dark = FigmaPalette(
    scaffoldBg: Color(0xFF0B0E15),
    cardBg: Color(0xFF121620),
    innerCardBg: Color(0xFF0E121B),
    navBg: Color(0xFF10141E),
    border: Color(0xCC1D293D),
    borderSubtle: Color(0x991D293D),
    accent: Color(0xFF38BDF8),
    accentSoftBg: Color(0x2638BDF8),
    accentBorder: Color(0x8038BDF8),
    onAccent: Color(0xFF020618),
    secondaryAccent: Color(0xFFA78BFA),
    textPrimary: Color(0xFFF1F5F9),
    textSecondary: Color(0xFFCAD5E2),
    textMuted: Color(0xFF90A1B9),
    textSubtle: Color(0xFF62748E),
    buttonSurface: Color(0xFF191E2B),
    danger: Color(0xFFFF637E),
    warning: Color(0xFFFFD230),
    pulseAccent: Color(0xFF34D399),
    pulseGradientEnd: Color(0xFF162F30),
    pulseBorder: Color(0x4034D399),
    onPulse: Color(0xFF05080F),
    vortexAccent: Color(0xFF38BDF8),
    vortexGradientEnd: Color(0xFF172C3C),
    vortexBorder: Color(0xFF38BDF8),
    onVortex: Color(0xFF020618),
    apexAccent: Color(0xFFF59E0B),
    apexGradientEnd: Color(0xFF30281D),
    apexBorder: Color(0x40F59E0B),
    onApex: Color(0xFF05080F),
  );

  static const light = FigmaPalette(
    scaffoldBg: Color(0xFFF4F6FA),
    cardBg: Color(0xFFFFFFFF),
    innerCardBg: Color(0xFFF1F4F8),
    navBg: Color(0xFFF8FAFC),
    border: Color(0xCCE2E8F0),
    borderSubtle: Color(0x99E2E8F0),
    accent: Color(0xFF0284C7),
    accentSoftBg: Color(0x2638BDF8),
    accentBorder: Color(0x800284C7),
    onAccent: Color(0xFFF8FAFC),
    secondaryAccent: Color(0xFF7C3AED),
    textPrimary: Color(0xFF020618),
    textSecondary: Color(0xFF1D293D),
    textMuted: Color(0xFF45556C),
    textSubtle: Color(0xFF62748E),
    buttonSurface: Color(0xFFEEF1F6),
    danger: Color(0xFFEC003F),
    warning: Color(0xFFBB4D00),
    pulseAccent: Color(0xFF059669),
    pulseGradientEnd: Color(0xFFDFF1EB),
    pulseBorder: Color(0x40059669),
    onPulse: Color(0xFFFFFFFF),
    vortexAccent: Color(0xFF0284C7),
    vortexGradientEnd: Color(0xFFDEEFF8),
    vortexBorder: Color(0xFF0284C7),
    onVortex: Color(0xFFFFFFFF),
    apexAccent: Color(0xFFB45309),
    apexGradientEnd: Color(0xFFF5E9DF),
    apexBorder: Color(0x40B45309),
    onApex: Color(0xFFFFFFFF),
  );

  static FigmaPalette of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}

class FigmaTheme {
  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: FigmaPalette.dark.scaffoldBg,
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF38BDF8),
      onPrimary: Color(0xFF020618),
      surface: Color(0xFF121620),
      onSurface: Color(0xFFF1F5F9),
      error: Color(0xFFFF637E),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: FigmaPalette.dark.cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: FigmaPalette.dark.border),
      ),
    ),
  );

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: FigmaPalette.light.scaffoldBg,
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF0284C7),
      onPrimary: Color(0xFFF8FAFC),
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFF020618),
      error: Color(0xFFEC003F),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: FigmaPalette.light.cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: FigmaPalette.light.border),
      ),
    ),
  );
}