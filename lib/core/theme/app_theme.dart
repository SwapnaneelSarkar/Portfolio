import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colour tokens for the workspace UI, in a light and a dark variant.
///
/// Status colours mean the same thing everywhere: [shipped] is done,
/// [progress] is ongoing, [docs] marks written work. [accent] is reserved for
/// "you are here" moments: the active nav item, today on the roadmap, focus.
@immutable
class Palette extends ThemeExtension<Palette> {
  final Brightness brightness;

  /// Window chrome behind the sidebar and main panel.
  final Color frame;

  /// The page itself, behind cards. Tinted, never plain white.
  final Color page;

  /// The overview's hero.
  final Color mist;

  /// Cards.
  final Color surface;

  /// Inset areas: inputs, group headers, image wells.
  final Color sunken;
  final Color hover;
  final Color selected;
  final Color border;
  final Color borderStrong;

  final Color text;
  final Color textMuted;
  final Color textFaint;

  /// Primary buttons: ink on light, pale on dark.
  final Color primary;
  final Color onPrimary;

  /// Ink for "you are here" marks, focus rings and key figures.
  final Color accent;

  /// Hazard yellow: the one fill colour. Always carries dark text.
  final Color highlight;
  final Color shipped;
  final Color progress;
  final Color docs;
  final Color info;
  final Color danger;

  const Palette({
    required this.brightness,
    required this.frame,
    required this.page,
    required this.mist,
    required this.surface,
    required this.sunken,
    required this.hover,
    required this.selected,
    required this.border,
    required this.borderStrong,
    required this.text,
    required this.textMuted,
    required this.textFaint,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.highlight,
    required this.shipped,
    required this.progress,
    required this.docs,
    required this.info,
    required this.danger,
  });

  static const light = Palette(
    brightness: Brightness.light,
    frame: Color(0xFFF2F2EF),
    page: Color(0xFFFFFFFF),
    mist: Color(0xFFF6F6F3),
    surface: Color(0xFFFFFFFF),
    sunken: Color(0xFFF4F4F1),
    hover: Color(0xFFEFEFEB),
    selected: Color(0xFFE6E6E1),
    border: Color(0xFFDEDED9),
    borderStrong: Color(0xFF9A9A94),
    text: Color(0xFF0A0A0A),
    textMuted: Color(0xFF3D3D3A),
    textFaint: Color(0xFF5E5E59),
    primary: Color(0xFF0A0A0A),
    onPrimary: Color(0xFFFFFFFF),
    accent: Color(0xFF0A0A0A),
    highlight: Color(0xFFFFD400),
    shipped: Color(0xFF1E7F4F),
    progress: Color(0xFFA96F00),
    docs: Color(0xFF8E3D76),
    info: Color(0xFF2B5FA8),
    danger: Color(0xFFBF2F2F),
  );

  /// The sidebar and other frame-coloured blocks while the light theme is
  /// on: paper grey, with the selected row in hazard yellow. Widgets inside
  /// read it as their palette, so nothing needs a special case.
  static const rail = Palette(
    brightness: Brightness.light,
    frame: Color(0xFFF2F2EF),
    page: Color(0xFFF2F2EF),
    mist: Color(0xFFF2F2EF),
    surface: Color(0xFFFFFFFF),
    sunken: Color(0xFFE8E8E4),
    hover: Color(0xFFE8E8E4),
    selected: Color(0xFFFFD400),
    border: Color(0xFFD6D6D0),
    borderStrong: Color(0xFF9A9A94),
    text: Color(0xFF0A0A0A),
    textMuted: Color(0xFF3D3D3A),
    textFaint: Color(0xFF55554F),
    primary: Color(0xFF0A0A0A),
    onPrimary: Color(0xFFFFFFFF),
    accent: Color(0xFF0A0A0A),
    highlight: Color(0xFFFFD400),
    shipped: Color(0xFF1E7F4F),
    progress: Color(0xFFA96F00),
    docs: Color(0xFF8E3D76),
    info: Color(0xFF2B5FA8),
    danger: Color(0xFFBF2F2F),
  );

  static const dark = Palette(
    brightness: Brightness.dark,
    frame: Color(0xFF0A0A0A),
    page: Color(0xFF111111),
    mist: Color(0xFF161616),
    surface: Color(0xFF171717),
    sunken: Color(0xFF1E1E1E),
    hover: Color(0xFF1C1C1C),
    selected: Color(0xFF262626),
    border: Color(0xFF2A2A2A),
    borderStrong: Color(0xFF4A4A4A),
    text: Color(0xFFF2F2F0),
    textMuted: Color(0xFFB5B5B0),
    textFaint: Color(0xFF9A9A95),
    primary: Color(0xFFF2F2F0),
    onPrimary: Color(0xFF111111),
    accent: Color(0xFFFFD60A),
    highlight: Color(0xFFFFD60A),
    shipped: Color(0xFF45C587),
    progress: Color(0xFFE8B040),
    docs: Color(0xFFD48FC0),
    info: Color(0xFF82AEF5),
    danger: Color(0xFFFF7B73),
  );

  bool get isDark => brightness == Brightness.dark;

  /// Background tint for a coloured badge or bar.
  Color tint(Color c) => c.withValues(alpha: isDark ? 0.18 : 0.11);

  /// [c] as a text colour. The light palette's status colours are tuned for
  /// icons and bars (3:1); small text on their own tint needs 4.5:1.
  Color ink(Color c) => isDark ? c : Color.lerp(c, text, 0.35)!;

  @override
  Palette copyWith() => this;

  @override
  Palette lerp(Palette? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

extension PaletteContext on BuildContext {
  Palette get palette => Theme.of(this).extension<Palette>()!;
}

/// Bricolage Grotesque for page titles only, IBM Plex Sans for the interface,
/// IBM Plex Mono for dates, counts and keyboard hints.
class AppText {
  static TextStyle display({
    double size = 40,
    FontWeight weight = FontWeight.w600,
    Color? color,
    double height = 1.05,
    double letterSpacing = -1,
  }) {
    return GoogleFonts.bricolageGrotesque(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle ui({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color? color,
    double height = 1.45,
    double letterSpacing = 0,
  }) {
    return GoogleFonts.ibmPlexSans(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle mono({
    double size = 12,
    FontWeight weight = FontWeight.w400,
    Color? color,
    double letterSpacing = 0,
    double? height,
  }) {
    return GoogleFonts.ibmPlexMono(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }
}

class AppLayout {
  /// Below this the sidebar becomes a drawer.
  static const double sidebarBreakpoint = 1024;

  /// Below this the app gets a bottom tab bar.
  static const double mobileBreakpoint = 720;

  static const double sidebarWidth = 248;
  static const double topBarHeight = 52;
  static const double maxContentWidth = 1080;

  static double width(BuildContext context) => MediaQuery.sizeOf(context).width;
  static bool hasSidebar(BuildContext context) =>
      width(context) >= sidebarBreakpoint;
  static bool isMobile(BuildContext context) =>
      width(context) < mobileBreakpoint;

  static double gutter(BuildContext context) => isMobile(context) ? 16 : 40;
}

class AppTheme {
  static final ThemeData light = _build(Palette.light);
  static final ThemeData dark = _build(Palette.dark);
  static final ThemeData _rail = _build(Palette.rail);

  /// Theme for ink blocks: [Palette.rail] on the light theme. The dark
  /// theme is already dark, so it keeps its own.
  static ThemeData railOf(BuildContext context) =>
      context.palette.isDark ? Theme.of(context) : _rail;

  static ThemeData _build(Palette p) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: p.brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: p.highlight,
        brightness: p.brightness,
      ).copyWith(
        primary: p.primary,
        onPrimary: p.onPrimary,
        secondary: p.accent,
        surface: p.surface,
        onSurface: p.text,
        error: p.danger,
        outline: p.borderStrong,
        outlineVariant: p.border,
      ),
    );

    final textTheme = GoogleFonts.ibmPlexSansTextTheme(base.textTheme).apply(
      bodyColor: p.text,
      displayColor: p.text,
    );

    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    );
    final buttonText = AppText.ui(size: 14, weight: FontWeight.w500);
    const buttonPadding = EdgeInsets.symmetric(horizontal: 14, vertical: 10);

    return base.copyWith(
      scaffoldBackgroundColor: p.frame,
      canvasColor: p.surface,
      dividerColor: p.border,
      textTheme: textTheme,
      splashFactory: NoSplash.splashFactory,
      hoverColor: p.hover,
      focusColor: p.accent.withValues(alpha: 0.14),
      highlightColor: Colors.transparent,
      extensions: [p],
      dividerTheme: DividerThemeData(color: p.border, thickness: 1, space: 1),
      iconTheme: IconThemeData(color: p.textMuted, size: 18),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.primary,
          foregroundColor: p.onPrimary,
          minimumSize: const Size(0, 36),
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: buttonText,
        ).copyWith(
          overlayColor: WidgetStatePropertyAll(
            p.onPrimary.withValues(alpha: 0.1),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.text,
          backgroundColor: p.surface,
          minimumSize: const Size(0, 36),
          padding: buttonPadding,
          shape: buttonShape,
          side: BorderSide(color: p.borderStrong),
          textStyle: buttonText,
        ).copyWith(
          overlayColor: WidgetStatePropertyAll(p.hover),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.textMuted,
          minimumSize: const Size(0, 32),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          shape: buttonShape,
          textStyle: buttonText,
        ).copyWith(
          overlayColor: WidgetStatePropertyAll(p.hover),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: p.textMuted,
          minimumSize: const Size(34, 34),
          padding: const EdgeInsets.all(8),
          iconSize: 18,
          shape: buttonShape,
        ).copyWith(
          overlayColor: WidgetStatePropertyAll(p.hover),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.sunken,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        hintStyle: AppText.ui(size: 14, color: p.textFaint),
        errorStyle: AppText.ui(size: 12, color: p.danger),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: p.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: p.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: p.accent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: p.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: p.danger, width: 1.5),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.accent,
        selectionColor: p.highlight.withValues(alpha: 0.5),
      ),
      tooltipTheme: TooltipThemeData(
        waitDuration: const Duration(milliseconds: 350),
        textStyle: AppText.ui(size: 12, color: p.isDark ? p.frame : Colors.white),
        decoration: BoxDecoration(
          color: p.isDark ? p.text : p.primary,
          borderRadius: BorderRadius.circular(6),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.isDark ? p.text : p.primary,
        contentTextStyle: AppText.ui(
          size: 14,
          color: p.isDark ? p.frame : Colors.white,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        width: 420,
      ),
      scrollbarTheme: ScrollbarThemeData(
        thickness: const WidgetStatePropertyAll(6),
        radius: const Radius.circular(6),
        thumbColor: WidgetStatePropertyAll(p.borderStrong),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: p.frame,
        shape: const RoundedRectangleBorder(),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: p.borderStrong,
      ),
    );
  }
}
