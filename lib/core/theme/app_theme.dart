import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ─── Dynamic Palette ───
class AppPalette extends ThemeExtension<AppPalette> {
  final Color background;
  final Color surface;
  final Color surfaceLight;
  final Color shadowDark;
  final Color shadowLight;
  final Color accentPrimary;
  final Color accentSecondary;
  final Color accentGold;
  final Color textPrimary;
  final Color textSecondary;
  final Color textDimmed;
  final Color success;
  final Color warning;
  final Color error;
  final Color info;
  final Color glassWhite;
  final Color glassBorder;
  final Color fajrColor;
  final Color sunriseColor;
  final Color dhuhrColor;
  final Color asrColor;
  final Color maghribColor;
  final Color ishaColor;
  final LinearGradient accentGradient;
  final LinearGradient goldGradient;

  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceLight,
    required this.shadowDark,
    required this.shadowLight,
    required this.accentPrimary,
    required this.accentSecondary,
    required this.accentGold,
    required this.textPrimary,
    required this.textSecondary,
    required this.textDimmed,
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
    required this.glassWhite,
    required this.glassBorder,
    required this.fajrColor,
    required this.sunriseColor,
    required this.dhuhrColor,
    required this.asrColor,
    required this.maghribColor,
    required this.ishaColor,
    required this.accentGradient,
    required this.goldGradient,
  });

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceLight,
    Color? shadowDark,
    Color? shadowLight,
    Color? accentPrimary,
    Color? accentSecondary,
    Color? accentGold,
    Color? textPrimary,
    Color? textSecondary,
    Color? textDimmed,
    Color? success,
    Color? warning,
    Color? error,
    Color? info,
    Color? glassWhite,
    Color? glassBorder,
    Color? fajrColor,
    Color? sunriseColor,
    Color? dhuhrColor,
    Color? asrColor,
    Color? maghribColor,
    Color? ishaColor,
    LinearGradient? accentGradient,
    LinearGradient? goldGradient,
  }) {
    return AppPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceLight: surfaceLight ?? this.surfaceLight,
      shadowDark: shadowDark ?? this.shadowDark,
      shadowLight: shadowLight ?? this.shadowLight,
      accentPrimary: accentPrimary ?? this.accentPrimary,
      accentSecondary: accentSecondary ?? this.accentSecondary,
      accentGold: accentGold ?? this.accentGold,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textDimmed: textDimmed ?? this.textDimmed,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      info: info ?? this.info,
      glassWhite: glassWhite ?? this.glassWhite,
      glassBorder: glassBorder ?? this.glassBorder,
      fajrColor: fajrColor ?? this.fajrColor,
      sunriseColor: sunriseColor ?? this.sunriseColor,
      dhuhrColor: dhuhrColor ?? this.dhuhrColor,
      asrColor: asrColor ?? this.asrColor,
      maghribColor: maghribColor ?? this.maghribColor,
      ishaColor: ishaColor ?? this.ishaColor,
      accentGradient: accentGradient ?? this.accentGradient,
      goldGradient: goldGradient ?? this.goldGradient,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceLight: Color.lerp(surfaceLight, other.surfaceLight, t)!,
      shadowDark: Color.lerp(shadowDark, other.shadowDark, t)!,
      shadowLight: Color.lerp(shadowLight, other.shadowLight, t)!,
      accentPrimary: Color.lerp(accentPrimary, other.accentPrimary, t)!,
      accentSecondary: Color.lerp(accentSecondary, other.accentSecondary, t)!,
      accentGold: Color.lerp(accentGold, other.accentGold, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textDimmed: Color.lerp(textDimmed, other.textDimmed, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      info: Color.lerp(info, other.info, t)!,
      glassWhite: Color.lerp(glassWhite, other.glassWhite, t)!,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t)!,
      fajrColor: Color.lerp(fajrColor, other.fajrColor, t)!,
      sunriseColor: Color.lerp(sunriseColor, other.sunriseColor, t)!,
      dhuhrColor: Color.lerp(dhuhrColor, other.dhuhrColor, t)!,
      asrColor: Color.lerp(asrColor, other.asrColor, t)!,
      maghribColor: Color.lerp(maghribColor, other.maghribColor, t)!,
      ishaColor: Color.lerp(ishaColor, other.ishaColor, t)!,
      accentGradient: LinearGradient.lerp(accentGradient, other.accentGradient, t)!,
      goldGradient: LinearGradient.lerp(goldGradient, other.goldGradient, t)!,
    );
  }

  Color prayerColor(int index) {
    switch (index) {
      case 0: return fajrColor;
      case 1: return sunriseColor;
      case 2: return dhuhrColor;
      case 3: return asrColor;
      case 4: return maghribColor;
      case 5: return ishaColor;
      default: return accentPrimary;
    }
  }

  // Neumorphic helpers based on current colors
  List<BoxShadow> raised({double depth = 6.0, double blur = 12.0}) => [
        BoxShadow(
          color: shadowDark,
          offset: Offset(depth, depth),
          blurRadius: blur,
        ),
        BoxShadow(
          color: shadowLight,
          offset: Offset(-depth, -depth),
          blurRadius: blur,
        ),
      ];

  List<BoxShadow> pressed({double depth = 4.0, double blur = 8.0}) => [
        BoxShadow(
          color: shadowDark.withValues(alpha: 0.8),
          offset: Offset(depth * 0.5, depth * 0.5),
          blurRadius: blur * 0.5,
        ),
      ];

  BoxDecoration container({
    NeuShape shape = NeuShape.raised,
    double borderRadius = 20.0,
    Color? color,
    Gradient? gradient,
    double depth = 6.0,
  }) {
    final bgColor = color ?? surface;
    return BoxDecoration(
      color: gradient == null ? bgColor : null,
      gradient: gradient,
      borderRadius: BorderRadius.circular(borderRadius),
      boxShadow: shape == NeuShape.raised
          ? raised(depth: depth)
          : shape == NeuShape.pressed
              ? pressed(depth: depth)
              : [],
      border: shape == NeuShape.raised ? Border.all(color: glassBorder, width: 0.5) : null,
    );
  }
}

enum NeuShape { flat, raised, pressed, concave }

extension BuildContextThemeX on BuildContext {
  AppPalette get colors => Theme.of(this).extension<AppPalette>()!;
}

/// ─── Predefined Palettes ───

final AppPalette darkPalette = AppPalette(
  background: const Color(0xFF1A1A2E),
  surface: const Color(0xFF16213E),
  surfaceLight: const Color(0xFF1F2B47),
  shadowDark: const Color(0xFF0D0D1A),
  shadowLight: const Color(0xFF232B45),
  accentPrimary: const Color(0xFF00D4AA),
  accentSecondary: const Color(0xFF7B61FF),
  accentGold: const Color(0xFFFFD700),
  textPrimary: const Color(0xFFF5F5F5),
  textSecondary: const Color(0xFF8B8FA3),
  textDimmed: const Color(0xFF5A5E72),
  success: const Color(0xFF00E676),
  warning: const Color(0xFFFFAB40),
  error: const Color(0xFFFF5252),
  info: const Color(0xFF448AFF),
  glassWhite: const Color(0x12FFFFFF),
  glassBorder: const Color(0x1AFFFFFF),
  fajrColor: const Color(0xFF4A90D9),
  sunriseColor: const Color(0xFFFFB347),
  dhuhrColor: const Color(0xFFFFD700),
  asrColor: const Color(0xFFFF8C42),
  maghribColor: const Color(0xFFE74C3C),
  ishaColor: const Color(0xFF8E44AD),
  accentGradient: const LinearGradient(
    colors: [Color(0xFF00D4AA), Color(0xFF7B61FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  ),
  goldGradient: const LinearGradient(
    colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  ),
);

final AppPalette lightPalette = AppPalette(
  background: const Color(0xFFE0E5EC),
  surface: const Color(0xFFE0E5EC),
  surfaceLight: const Color(0xFFF2F6FA),
  shadowDark: const Color(0xFFA3B1C6),
  shadowLight: const Color(0xFFFFFFFF),
  accentPrimary: const Color(0xFF00BFA5),
  accentSecondary: const Color(0xFF7B61FF),
  accentGold: const Color(0xFFD4AF37),
  textPrimary: const Color(0xFF2D3142),
  textSecondary: const Color(0xFF5A5E72),
  textDimmed: const Color(0xFF8B8FA3),
  success: const Color(0xFF00C853),
  warning: const Color(0xFFFF9100),
  error: const Color(0xFFFF1744),
  info: const Color(0xFF2979FF),
  glassWhite: const Color(0x33FFFFFF),
  glassBorder: const Color(0x1A000000),
  fajrColor: const Color(0xFF1976D2),
  sunriseColor: const Color(0xFFF57C00),
  dhuhrColor: const Color(0xFFFBC02D),
  asrColor: const Color(0xFFE64A19),
  maghribColor: const Color(0xFFD32F2F),
  ishaColor: const Color(0xFF7B1FA2),
  accentGradient: const LinearGradient(
    colors: [Color(0xFF00BFA5), Color(0xFF2D3142)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  ),
  goldGradient: const LinearGradient(
    colors: [Color(0xFFD4AF37), Color(0xFFB58900)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  ),
);

final AppPalette emeraldPalette = AppPalette(
  background: const Color(0xFF0B1713),
  surface: const Color(0xFF0A1F18),
  surfaceLight: const Color(0xFF123126),
  shadowDark: const Color(0xFF050B08),
  shadowLight: const Color(0xFF183D2A),
  accentPrimary: const Color(0xFF00E676),
  accentSecondary: const Color(0xFFFFD700),
  accentGold: const Color(0xFFFFD700),
  textPrimary: const Color(0xFFE8F5E9),
  textSecondary: const Color(0xFFA5D6A7),
  textDimmed: const Color(0xFF66BB6A),
  success: const Color(0xFF00E676),
  warning: const Color(0xFFFFB300),
  error: const Color(0xFFFF5252),
  info: const Color(0xFF29B6F6),
  glassWhite: const Color(0x1AFFFFFF),
  glassBorder: const Color(0x3300E676),
  fajrColor: const Color(0xFF29B6F6),
  sunriseColor: const Color(0xFFFFB300),
  dhuhrColor: const Color(0xFFFFD700),
  asrColor: const Color(0xFFFF8A65),
  maghribColor: const Color(0xFFEF5350),
  ishaColor: const Color(0xFFAB47BC),
  accentGradient: const LinearGradient(
    colors: [Color(0xFF00E676), Color(0xFFFFD700)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  ),
  goldGradient: const LinearGradient(
    colors: [Color(0xFFFFD700), Color(0xFFFFA000)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  ),
);

final AppPalette oceanPalette = AppPalette(
  background: const Color(0xFF0F172A),
  surface: const Color(0xFF1E293B),
  surfaceLight: const Color(0xFF334155),
  shadowDark: const Color(0xFF080C17),
  shadowLight: const Color(0xFF28364E),
  accentPrimary: const Color(0xFF38BDF8),
  accentSecondary: const Color(0xFF818CF8),
  accentGold: const Color(0xFFFBBF24),
  textPrimary: const Color(0xFFF8FAFC),
  textSecondary: const Color(0xFF94A3B8),
  textDimmed: const Color(0xFF64748B),
  success: const Color(0xFF34D399),
  warning: const Color(0xFFFBBF24),
  error: const Color(0xFFF87171),
  info: const Color(0xFF60A5FA),
  glassWhite: const Color(0x1AFFFFFF),
  glassBorder: const Color(0x3338BDF8),
  fajrColor: const Color(0xFF60A5FA),
  sunriseColor: const Color(0xFFFBBF24),
  dhuhrColor: const Color(0xFFFDE047),
  asrColor: const Color(0xFFF97316),
  maghribColor: const Color(0xFFEF4444),
  ishaColor: const Color(0xFF8B5CF6),
  accentGradient: const LinearGradient(
    colors: [Color(0xFF38BDF8), Color(0xFF818CF8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  ),
  goldGradient: const LinearGradient(
    colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  ),
);

final AppPalette desertPalette = AppPalette(
  background: const Color(0xFF241A17),
  surface: const Color(0xFF362723),
  surfaceLight: const Color(0xFF4A3731),
  shadowDark: const Color(0xFF16100E),
  shadowLight: const Color(0xFF46332D),
  accentPrimary: const Color(0xFFE07A5F),
  accentSecondary: const Color(0xFFF2CC8F),
  accentGold: const Color(0xFFF2CC8F),
  textPrimary: const Color(0xFFFFF3E0),
  textSecondary: const Color(0xFFBCAAA4),
  textDimmed: const Color(0xFF8D6E63),
  success: const Color(0xFF81C784),
  warning: const Color(0xFFFFB74D),
  error: const Color(0xFFE57373),
  info: const Color(0xFF64B5F6),
  glassWhite: const Color(0x1AFFFFFF),
  glassBorder: const Color(0x33E07A5F),
  fajrColor: const Color(0xFF64B5F6),
  sunriseColor: const Color(0xFFFFB74D),
  dhuhrColor: const Color(0xFFF2CC8F),
  asrColor: const Color(0xFFE07A5F),
  maghribColor: const Color(0xFFD84315),
  ishaColor: const Color(0xFF5E35B1),
  accentGradient: const LinearGradient(
    colors: [Color(0xFFE07A5F), Color(0xFFF2CC8F)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  ),
  goldGradient: const LinearGradient(
    colors: [Color(0xFFF2CC8F), Color(0xFFD4A373)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  ),
);

final AppPalette amethystPalette = AppPalette(
  background: const Color(0xFF1A1025),
  surface: const Color(0xFF2D1B40),
  surfaceLight: const Color(0xFF41275C),
  shadowDark: const Color(0xFF0E0814),
  shadowLight: const Color(0xFF392352),
  accentPrimary: const Color(0xFFD38CF5),
  accentSecondary: const Color(0xFF00E5FF),
  accentGold: const Color(0xFFFFD54F),
  textPrimary: const Color(0xFFF3E5F5),
  textSecondary: const Color(0xFFCE93D8),
  textDimmed: const Color(0xFFAB47BC),
  success: const Color(0xFF69F0AE),
  warning: const Color(0xFFFFD54F),
  error: const Color(0xFFFF5252),
  info: const Color(0xFF40C4FF),
  glassWhite: const Color(0x1AFFFFFF),
  glassBorder: const Color(0x33D38CF5),
  fajrColor: const Color(0xFF40C4FF),
  sunriseColor: const Color(0xFFFFD54F),
  dhuhrColor: const Color(0xFFFFCA28),
  asrColor: const Color(0xFFFF8A65),
  maghribColor: const Color(0xFFEF5350),
  ishaColor: const Color(0xFF7E57C2),
  accentGradient: const LinearGradient(
    colors: [Color(0xFFD38CF5), Color(0xFF00E5FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  ),
  goldGradient: const LinearGradient(
    colors: [Color(0xFFFFD54F), Color(0xFFFFCA28)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  ),
);

final AppPalette crimsonPalette = AppPalette(
  background: const Color(0xFF190F0F),
  surface: const Color(0xFF2A1616),
  surfaceLight: const Color(0xFF3E2020),
  shadowDark: const Color(0xFF0D0808),
  shadowLight: const Color(0xFF371D1D),
  accentPrimary: const Color(0xFFFF4D4D),
  accentSecondary: const Color(0xFFFF8A65),
  accentGold: const Color(0xFFFFB300),
  textPrimary: const Color(0xFFFFEBEE),
  textSecondary: const Color(0xFFEF9A9A),
  textDimmed: const Color(0xFFE57373),
  success: const Color(0xFF00E676),
  warning: const Color(0xFFFFB300),
  error: const Color(0xFFD50000),
  info: const Color(0xFF03A9F4),
  glassWhite: const Color(0x1AFFFFFF),
  glassBorder: const Color(0x33FF4D4D),
  fajrColor: const Color(0xFF03A9F4),
  sunriseColor: const Color(0xFFFFB300),
  dhuhrColor: const Color(0xFFFFCA28),
  asrColor: const Color(0xFFFF8A65),
  maghribColor: const Color(0xFFD50000),
  ishaColor: const Color(0xFF512DA8),
  accentGradient: const LinearGradient(
    colors: [Color(0xFFFF4D4D), Color(0xFFFF8A65)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  ),
  goldGradient: const LinearGradient(
    colors: [Color(0xFFFFB300), Color(0xFFFF8F00)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  ),
);

/// ─── App Theme Generators ───
class AppTheme {
  AppTheme._();

  static ThemeData getTheme(AppPalette palette, Brightness brightness) {
    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: palette.background,
      primaryColor: palette.accentPrimary,
      extensions: [palette],
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: palette.accentPrimary,
        onPrimary: palette.surface,
        secondary: palette.accentSecondary,
        onSecondary: palette.textPrimary,
        surface: palette.surface,
        onSurface: palette.textPrimary,
        error: palette.error,
        onError: palette.textPrimary,
      ),
      textTheme: GoogleFonts.outfitTextTheme(
        TextTheme(
          displayLarge: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w700,
            color: palette.textPrimary,
            letterSpacing: -0.5,
          ),
          displayMedium: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w600,
            color: palette.textPrimary,
          ),
          headlineLarge: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: palette.textPrimary,
          ),
          headlineMedium: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: palette.textPrimary,
          ),
          titleLarge: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: palette.textPrimary,
          ),
          titleMedium: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: palette.textPrimary,
          ),
          bodyLarge: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: palette.textPrimary,
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: palette.textSecondary,
          ),
          labelLarge: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: palette.textPrimary,
            letterSpacing: 0.5,
          ),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: palette.textPrimary,
        ),
        iconTheme: IconThemeData(color: palette.textPrimary),
      ),
      iconTheme: IconThemeData(color: palette.textSecondary, size: 24),
      dividerColor: palette.glassBorder,
      splashColor: palette.accentPrimary.withValues(alpha: 0.1),
      highlightColor: palette.accentPrimary.withValues(alpha: 0.05),
    );
  }

  // Quick access 
  static ThemeData get darkTheme => getTheme(darkPalette, Brightness.dark);
  static ThemeData get lightTheme => getTheme(lightPalette, Brightness.light);
  static ThemeData get emeraldTheme => getTheme(emeraldPalette, Brightness.dark);
  static ThemeData get oceanTheme => getTheme(oceanPalette, Brightness.dark);
  static ThemeData get desertTheme => getTheme(desertPalette, Brightness.dark);
  static ThemeData get amethystTheme => getTheme(amethystPalette, Brightness.dark);
  static ThemeData get crimsonTheme => getTheme(crimsonPalette, Brightness.dark);
}
