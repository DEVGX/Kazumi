import 'dart:io';

import 'package:flutter/material.dart';
import 'package:kazumi/utils/apple_squircle.dart';
import 'package:kazumi/utils/constants.dart';

/// Apple TV (tvOS / HIG Liquid Glass + Standard Materials) palette tokens.
/// Contrast values aligned with apple-design-skill `references/tokens.md`.
abstract final class AppleTvColors {
  // Accent tokens verified for >= 4.5:1 contrast with white button text.
  static const Color accentDark = Color(0xFF0A84FF);
  static const Color accentFillDark = Color(0xFF0974DF);
  static const Color accentTextDark = Color(0xFF3F9EFF);
  static const Color accentLight = Color(0xFF007AFF);
  static const Color accentFillLight = Color(0xFF0071EC);
  static const Color accentTextLight = Color(0xFF0062CE);

  static const Color switchActiveDark = Color(0xFF30D158);
  static const Color switchActiveLight = Color(0xFF34C759);

  // Dark cinema hierarchy (default): semantic systemGroupedBackground / secondarySystemGroupedBackground.
  static const Color darkCanvas = Color(0xFF000000);
  static const Color darkLayer = Color(0xFF0A0A0C);
  static const Color darkCard = Color(0xFF1C1C1E);
  static const Color darkElevated = Color(0xFF2C2C2E);
  static const Color darkControl = Color(0xFF3A3A3C);
  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0x99EBEBF5); // rgba(235,235,245,0.60)
  static const Color darkTextTertiary = Color(0x66EBEBF5);
  static const Color darkSeparator = Color(0xFF2C2C2E);

  // Light Apple grouped hierarchy.
  static const Color lightCanvas = Color(0xFFF2F2F7);
  static const Color lightLayer = Color(0xFFF2F2F7);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightElevated = Color(0xFFFFFFFF);
  static const Color lightControl = Color(0xFFE5E5EA);
  static const Color lightTextPrimary = Color(0xFF000000);
  static const Color lightTextSecondary = Color(0xBA3C3C43); // rgba(60,60,67,0.73) >= 4.5:1
  static const Color lightTextTertiary = Color(0x993C3C43);
  static const Color lightSeparator = Color(0xFFDCDCE1);

  // Window close hover red.
  static const Color closeHoverBg = Color(0xFFE5484D);
  static const Color closePressedBg = Color(0xFFC6363B);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color canvas(BuildContext context) =>
      isDark(context) ? darkCanvas : lightCanvas;

  /// Standard opaque elevated material for the content layer (no Liquid Glass).
  static Color cardBg(BuildContext context) =>
      isDark(context) ? darkCard : lightCard;

  static Color separator(BuildContext context) =>
      isDark(context) ? darkSeparator : lightSeparator;

  static Color controlFill(BuildContext context) => isDark(context)
      ? const Color(0x3D787880) // rgba(120,120,128,0.24)
      : const Color(0x1F787880); // rgba(120,120,128,0.12)

  static Color accentFill(BuildContext context) =>
      isDark(context) ? accentFillDark : accentFillLight;

  static Color accentText(BuildContext context) =>
      isDark(context) ? accentTextDark : accentTextLight;

  static Color glassBorder(BuildContext context) => isDark(context)
      ? Colors.white.withValues(alpha: 0.12)
      : Colors.black.withValues(alpha: 0.08);

  static Color specularHighlight(BuildContext context) => isDark(context)
      ? Colors.white.withValues(alpha: 0.34)
      : Colors.black.withValues(alpha: 0.18);

  static Color subtleHover(BuildContext context) => isDark(context)
      ? Colors.white.withValues(alpha: 0.09)
      : Colors.black.withValues(alpha: 0.045);

  static Color subtlePressed(BuildContext context) => isDark(context)
      ? Colors.white.withValues(alpha: 0.06)
      : Colors.black.withValues(alpha: 0.03);

  static Color textPrimary(BuildContext context) =>
      isDark(context) ? darkTextPrimary : lightTextPrimary;

  static Color textSecondary(BuildContext context) =>
      isDark(context) ? darkTextSecondary : lightTextSecondary;
}

/// Compatibility alias so existing shell helpers stay cleanly decoupled.
abstract final class Win11Colors {
  static const Color accentLight = AppleTvColors.accentLight;
  static const Color accentDark = AppleTvColors.accentDark;
  static const Color darkControlBg = AppleTvColors.darkControl;
  static const Color lightTextPrimary = AppleTvColors.lightTextPrimary;
  static const Color darkTextPrimary = AppleTvColors.darkTextPrimary;
  static const Color closeHoverBg = AppleTvColors.closeHoverBg;
  static const Color closePressedBg = AppleTvColors.closePressedBg;

  static bool isDark(BuildContext context) => AppleTvColors.isDark(context);
  static Color micaBase(BuildContext context) => AppleTvColors.canvas(context);
  static Color layerBg(BuildContext context) => AppleTvColors.canvas(context);
  static Color cardBg(BuildContext context) => AppleTvColors.cardBg(context);
  static Color stroke(BuildContext context) => AppleTvColors.glassBorder(context);
  static Color subtleHover(BuildContext context) =>
      AppleTvColors.subtleHover(context);
  static Color subtlePressed(BuildContext context) =>
      AppleTvColors.subtlePressed(context);
}

/// Returns the default seed/accent color for the current platform.
Color defaultAppThemeColor() {
  return Platform.isWindows ? AppleTvColors.accentDark : Colors.green;
}

/// Whether the Apple TV desktop theme is active.
bool get useWin11Style => Platform.isWindows;

/// Builds the application ThemeData, applying the Apple TV cinematic glass
/// theme on Windows while keeping stock Material 3 on other platforms.
ThemeData buildAppTheme({
  required Brightness brightness,
  required String? fontFamily,
  Color? color,
  ColorScheme? colorScheme,
}) {
  if (!Platform.isWindows) {
    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      brightness: brightness,
      colorSchemeSeed: color,
      colorScheme: colorScheme,
      progressIndicatorTheme: progressIndicatorTheme2024,
      sliderTheme: sliderTheme2024,
      pageTransitionsTheme: pageTransitionsTheme2024,
    );
  }

  final isDark = brightness == Brightness.dark;
  final seedColor =
      color ?? (isDark ? AppleTvColors.accentDark : AppleTvColors.accentLight);
  final baseScheme = colorScheme ??
      ColorScheme.fromSeed(
        seedColor: seedColor,
        brightness: brightness,
      );

  final canvas = isDark ? AppleTvColors.darkCanvas : AppleTvColors.lightCanvas;
  final cardBg = isDark ? AppleTvColors.darkCard : AppleTvColors.lightCard;
  final elevated =
      isDark ? AppleTvColors.darkElevated : AppleTvColors.lightElevated;
  final control =
      isDark ? AppleTvColors.darkControl : AppleTvColors.lightControl;
  final stroke = isDark
      ? Colors.white.withValues(alpha: 0.11)
      : Colors.black.withValues(alpha: 0.08);
  final strongStroke = isDark
      ? Colors.white.withValues(alpha: 0.20)
      : Colors.black.withValues(alpha: 0.14);
  final textPrimary =
      isDark ? AppleTvColors.darkTextPrimary : AppleTvColors.lightTextPrimary;
  final textSecondary = isDark
      ? AppleTvColors.darkTextSecondary
      : AppleTvColors.lightTextSecondary;

  final accent = colorScheme != null
      ? colorScheme.primary
      : (seedColor == AppleTvColors.accentDark ||
              seedColor == AppleTvColors.accentLight
          ? (isDark ? AppleTvColors.accentDark : AppleTvColors.accentLight)
          : baseScheme.primary);
  final onAccent = colorScheme != null ? colorScheme.onPrimary : Colors.white;

  final scheme = baseScheme.copyWith(
    primary: accent,
    onPrimary: onAccent,
    primaryContainer:
        isDark ? Colors.white.withValues(alpha: 0.10) : Colors.white,
    onPrimaryContainer: textPrimary,
    secondaryContainer: isDark
        ? Colors.white.withValues(alpha: 0.14)
        : Colors.black.withValues(alpha: 0.07),
    onSecondaryContainer: textPrimary,
    surface: canvas,
    onSurface: textPrimary,
    onSurfaceVariant: textSecondary,
    surfaceContainerLowest: isDark ? Colors.black : Colors.white,
    surfaceContainerLow: cardBg,
    surfaceContainer: cardBg,
    surfaceContainerHigh: elevated,
    surfaceContainerHighest: control,
    outline: strongStroke,
    outlineVariant: stroke,
    shadow: Colors.black.withValues(alpha: isDark ? 0.65 : 0.16),
  );

  final resolvedFontFamily = fontFamily ?? 'Segoe UI Variable Text';
  final fontFallback = fontFamily == null
      ? const [
          'Segoe UI Variable Display',
          'Segoe UI',
          'Microsoft YaHei UI',
          'Microsoft YaHei',
          'MI_Sans_Regular',
        ]
      : const [
          'PingFang SC',
          'PingFang SC Regular',
          '苹方',
          'SF Pro Display',
          'SF Pro Text',
          'MI_Sans_Regular',
          'Segoe UI Variable Display',
          'Segoe UI',
          'Microsoft YaHei UI',
          'Microsoft YaHei',
        ];

  final cardShape = AppleSquircleBorder.circular(
    14,
    side: BorderSide(color: stroke, width: 0.8),
  );

  final baseTheme = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: canvas,
    canvasColor: canvas,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    hoverColor: isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.045),
    focusColor: accent.withValues(alpha: 0.22),
    visualDensity: VisualDensity.standard,
    fontFamily: resolvedFontFamily,
    fontFamilyFallback: fontFallback,
    pageTransitionsTheme: pageTransitionsTheme2024,
  );

  final textTheme = baseTheme.textTheme.apply(
    bodyColor: textPrimary,
    displayColor: textPrimary,
    fontFamily: resolvedFontFamily,
    fontFamilyFallback: fontFallback,
  );

  return baseTheme.copyWith(
    textTheme: textTheme,
    iconTheme: IconThemeData(color: textSecondary, size: 20),
    dividerTheme: DividerThemeData(
      color: stroke,
      thickness: 0.8,
      space: 1,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: textTheme.titleLarge?.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: textPrimary,
      ),
    ),
    cardTheme: CardThemeData(
      color: cardBg,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      shape: cardShape,
      clipBehavior: Clip.antiAlias,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor:
          isDark ? const Color(0xFF1C1C1E) : const Color(0xFFFFFFFF),
      surfaceTintColor: Colors.transparent,
      elevation: 16,
      shadowColor: Colors.black.withValues(alpha: isDark ? 0.72 : 0.22),
      shape: AppleSquircleBorder.circular(
        22,
        side: BorderSide(color: stroke, width: 0.9),
      ),
      titleTextStyle: textTheme.titleMedium?.copyWith(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: textPrimary,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor:
          isDark ? const Color(0xFF1C1C1E) : const Color(0xFFFFFFFF),
      surfaceTintColor: Colors.transparent,
      elevation: 16,
      shape: AppleSquircleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        side: BorderSide(color: stroke, width: 0.9),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: isDark ? const Color(0xFF232326) : const Color(0xFFFFFFFF),
      surfaceTintColor: Colors.transparent,
      elevation: 12,
      shadowColor: Colors.black.withValues(alpha: isDark ? 0.65 : 0.18),
      shape: AppleSquircleBorder.circular(
        14,
        side: BorderSide(color: stroke, width: 0.8),
      ),
    ),
    menuTheme: MenuThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(
          isDark ? const Color(0xFF232326) : const Color(0xFFFFFFFF),
        ),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(12),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(6)),
        shape: WidgetStatePropertyAll(
          AppleSquircleBorder.circular(
            14,
            side: BorderSide(color: stroke, width: 0.8),
          ),
        ),
      ),
    ),
    menuButtonTheme: MenuButtonThemeData(
      style: ButtonStyle(
        shape: WidgetStatePropertyAll(
          AppleSquircleBorder.circular(10),
        ),
        minimumSize: const WidgetStatePropertyAll(Size(0, 36)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        elevation: const WidgetStatePropertyAll(0),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return isDark
                ? Colors.white.withValues(alpha: 0.10)
                : Colors.black.withValues(alpha: 0.08);
          }
          if (states.contains(WidgetState.hovered)) {
            return isDark ? Colors.white.withValues(alpha: 0.92) : accent.withValues(alpha: 0.90);
          }
          return isDark ? Colors.white : accent;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return textSecondary.withValues(alpha: 0.5);
          }
          return isDark ? Colors.black : Colors.white;
        }),
        minimumSize: const WidgetStatePropertyAll(Size(72, 38)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        ),
        textStyle: WidgetStatePropertyAll(
          textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
        shape: const WidgetStatePropertyAll(StadiumBorder()),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        elevation: const WidgetStatePropertyAll(0),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered)) {
            return isDark
                ? Colors.white.withValues(alpha: 0.18)
                : Colors.black.withValues(alpha: 0.08);
          }
          return isDark
              ? Colors.white.withValues(alpha: 0.11)
              : Colors.black.withValues(alpha: 0.05);
        }),
        foregroundColor: WidgetStatePropertyAll(textPrimary),
        minimumSize: const WidgetStatePropertyAll(Size(72, 38)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        ),
        shape: const WidgetStatePropertyAll(StadiumBorder()),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered)) {
            return isDark
                ? Colors.white.withValues(alpha: 0.12)
                : Colors.black.withValues(alpha: 0.05);
          }
          return isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.transparent;
        }),
        foregroundColor: WidgetStatePropertyAll(textPrimary),
        minimumSize: const WidgetStatePropertyAll(Size(72, 38)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        ),
        side: WidgetStatePropertyAll(BorderSide(color: stroke, width: 1)),
        shape: const WidgetStatePropertyAll(StadiumBorder()),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(48, 34)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        ),
        shape: const WidgetStatePropertyAll(StadiumBorder()),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        shape: const WidgetStatePropertyAll(CircleBorder()),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      elevation: 10,
      highlightElevation: 6,
      backgroundColor: isDark ? Colors.white : const Color(0xFF1D1D1F),
      foregroundColor: isDark ? Colors.black : Colors.white,
      shape: const StadiumBorder(),
      extendedSizeConstraints: const BoxConstraints(minHeight: 46),
      extendedPadding:
          const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
      extendedTextStyle: textTheme.labelLarge?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        height: 1.0,
      ),
    ),
    chipTheme: baseTheme.chipTheme.copyWith(
      backgroundColor: isDark
          ? Colors.white.withValues(alpha: 0.08)
          : Colors.black.withValues(alpha: 0.05),
      selectedColor: isDark ? Colors.white : const Color(0xFF1D1D1F),
      secondarySelectedColor: isDark ? Colors.white : const Color(0xFF1D1D1F),
      checkmarkColor: isDark ? Colors.black : Colors.white,
      iconTheme: IconThemeData(
        size: 16,
        color: textSecondary,
      ),
      side: WidgetStateBorderSide.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return BorderSide.none;
        }
        return BorderSide(color: stroke, width: 0.8);
      }),
      shape: const StadiumBorder(),
      labelStyle: WidgetStateTextStyle.resolveWith((states) {
        final base = textTheme.bodySmall ?? const TextStyle(fontSize: 12);
        if (states.contains(WidgetState.selected)) {
          return base.copyWith(
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.black : Colors.white,
          );
        }
        if (states.contains(WidgetState.disabled)) {
          return base.copyWith(
            fontWeight: FontWeight.w500,
            color: textSecondary.withValues(alpha: 0.5),
          );
        }
        return base.copyWith(
          fontWeight: FontWeight.w600,
          color: textPrimary,
        );
      }),
      secondaryLabelStyle: textTheme.bodySmall?.copyWith(
        fontWeight: FontWeight.w700,
        color: isDark ? Colors.black : Colors.white,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isDark
          ? Colors.white.withValues(alpha: 0.08)
          : Colors.black.withValues(alpha: 0.05),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: stroke, width: 0.8),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: stroke, width: 0.8),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: accent, width: 1.4),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(Colors.white),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return isDark
              ? AppleTvColors.switchActiveDark
              : AppleTvColors.switchActiveLight;
        }
        return isDark
            ? Colors.white.withValues(alpha: 0.18)
            : Colors.black.withValues(alpha: 0.14);
      }),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      side: BorderSide(color: strongStroke, width: 1.2),
    ),
    sliderTheme: SliderThemeData(
      trackHeight: 4,
      activeTrackColor: isDark ? Colors.white : accent,
      inactiveTrackColor: isDark
          ? Colors.white.withValues(alpha: 0.22)
          : Colors.black.withValues(alpha: 0.14),
      thumbColor: Colors.white,
      overlayColor: accent.withValues(alpha: 0.18),
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7.5),
      overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
      showValueIndicator: ShowValueIndicator.onDrag,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: isDark ? Colors.white : accent,
      linearTrackColor: isDark
          ? Colors.white.withValues(alpha: 0.16)
          : Colors.black.withValues(alpha: 0.08),
      linearMinHeight: 3,
    ),
    tabBarTheme: TabBarThemeData(
      dividerColor: Colors.transparent,
      indicatorColor: isDark ? Colors.white : textPrimary,
      indicatorSize: TabBarIndicatorSize.label,
      labelColor: textPrimary,
      unselectedLabelColor: textSecondary,
      labelStyle: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
      unselectedLabelStyle: textTheme.bodyMedium,
    ),
    listTileTheme: ListTileThemeData(
      shape: AppleSquircleBorder.circular(10),
      iconColor: textSecondary,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: isDark
          ? const Color(0xFF2C2C2E).withValues(alpha: 0.96)
          : Colors.white.withValues(alpha: 0.96),
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: textPrimary),
      elevation: 10,
      shape: AppleSquircleBorder.circular(
        14,
        side: BorderSide(color: stroke, width: 0.8),
      ),
    ),
    tooltipTheme: TooltipThemeData(
      waitDuration: const Duration(milliseconds: 420),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A2D) : const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: stroke, width: 0.8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.5 : 0.14),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      textStyle: textTheme.bodySmall?.copyWith(color: textPrimary),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    ),
    scrollbarTheme: ScrollbarThemeData(
      thickness: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.dragged)) {
          return 7;
        }
        return 4;
      }),
      radius: const Radius.circular(999),
      thumbColor: WidgetStateProperty.resolveWith((states) {
        final alpha = states.contains(WidgetState.hovered) ? 0.5 : 0.25;
        return (isDark ? Colors.white : Colors.black).withValues(alpha: alpha);
      }),
      crossAxisMargin: 3,
    ),
  );
}
