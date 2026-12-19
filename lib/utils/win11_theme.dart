import 'dart:io';

import 'package:flutter/material.dart';
import 'package:kazumi/utils/constants.dart';

/// Windows 11 Fluent Design palette & geometry tokens.
abstract final class Win11Colors {
  // Windows 11 classic accent blue.
  static const Color accentLight = Color(0xFF0067C0);
  static const Color accentDark = Color(0xFF60CDFF);

  // Light mode neutral Mica / Layer / Card hierarchy.
  static const Color lightMicaBase = Color(0xFFF3F3F3);
  static const Color lightLayerBg = Color(0xFFF9F9F9);
  static const Color lightCardBg = Color(0xFFFFFFFF);
  static const Color lightControlBg = Color(0xFFFBFBFB);
  static const Color lightControlHover = Color(0xFFF3F3F3);
  static const Color lightStroke = Color(0xFFE5E5E5);
  static const Color lightStrongStroke = Color(0xFFCCCCCC);
  static const Color lightTextPrimary = Color(0xFF1A1A1A);
  static const Color lightTextSecondary = Color(0xFF5D5D5D);

  // Dark mode neutral Mica / Layer / Card hierarchy.
  static const Color darkMicaBase = Color(0xFF202020);
  static const Color darkLayerBg = Color(0xFF272727);
  static const Color darkCardBg = Color(0xFF2C2C2C);
  static const Color darkControlBg = Color(0xFF333333);
  static const Color darkControlHover = Color(0xFF3D3D3D);
  static const Color darkStroke = Color(0xFF383838);
  static const Color darkStrongStroke = Color(0xFF4A4A4A);
  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFFC5C5C5);

  // Caption close hover color matching native Windows 11 chrome.
  static const Color closeHoverBg = Color(0xFFC42B1C);
  static const Color closePressedBg = Color(0xFF9F2317);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color micaBase(BuildContext context) =>
      isDark(context) ? darkMicaBase : lightMicaBase;

  static Color layerBg(BuildContext context) =>
      isDark(context) ? darkLayerBg : lightLayerBg;

  static Color cardBg(BuildContext context) =>
      isDark(context) ? darkCardBg : lightCardBg;

  static Color stroke(BuildContext context) =>
      isDark(context) ? darkStroke : lightStroke;

  static Color subtleHover(BuildContext context) => isDark(context)
      ? Colors.white.withValues(alpha: 0.06)
      : Colors.black.withValues(alpha: 0.045);

  static Color subtlePressed(BuildContext context) => isDark(context)
      ? Colors.white.withValues(alpha: 0.04)
      : Colors.black.withValues(alpha: 0.025);
}

/// Returns the default seed/accent color for the current platform.
Color defaultAppThemeColor() {
  return Platform.isWindows ? Win11Colors.accentLight : Colors.green;
}

/// Whether the crisp Windows 11 Fluent desktop styling should be applied.
bool get useWin11Style => Platform.isWindows;

/// Builds the application ThemeData, layering Windows 11 Fluent tokens on
/// Windows while preserving stock Material 3 on other platforms.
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
  final seedColor = color ?? Win11Colors.accentLight;
  final baseScheme = colorScheme ??
      ColorScheme.fromSeed(
        seedColor: seedColor,
        brightness: brightness,
      );

  final micaBase =
      isDark ? Win11Colors.darkMicaBase : Win11Colors.lightMicaBase;
  final layerBg = isDark ? Win11Colors.darkLayerBg : Win11Colors.lightLayerBg;
  final cardBg = isDark ? Win11Colors.darkCardBg : Win11Colors.lightCardBg;
  final controlBg =
      isDark ? Win11Colors.darkControlBg : Win11Colors.lightControlBg;
  final controlHover =
      isDark ? Win11Colors.darkControlHover : Win11Colors.lightControlHover;
  final stroke = isDark ? Win11Colors.darkStroke : Win11Colors.lightStroke;
  final strongStroke =
      isDark ? Win11Colors.darkStrongStroke : Win11Colors.lightStrongStroke;
  final textPrimary =
      isDark ? Win11Colors.darkTextPrimary : Win11Colors.lightTextPrimary;
  final textSecondary =
      isDark ? Win11Colors.darkTextSecondary : Win11Colors.lightTextSecondary;

  final winPrimary =
      colorScheme != null ? colorScheme.primary : (isDark && seedColor == Win11Colors.accentLight ? Win11Colors.accentDark : baseScheme.primary);
  final winOnPrimary =
      colorScheme != null ? colorScheme.onPrimary : (isDark && seedColor == Win11Colors.accentLight ? const Color(0xFF002D4B) : baseScheme.onPrimary);

  final scheme = baseScheme.copyWith(
    primary: winPrimary,
    onPrimary: winOnPrimary,
    primaryContainer: layerBg,
    onPrimaryContainer: textPrimary,
    secondaryContainer: isDark
        ? winPrimary.withValues(alpha: 0.18)
        : winPrimary.withValues(alpha: 0.10),
    onSecondaryContainer: isDark ? Colors.white : textPrimary,
    surface: layerBg,
    onSurface: textPrimary,
    onSurfaceVariant: textSecondary,
    surfaceContainerLowest: isDark ? const Color(0xFF1A1A1A) : Colors.white,
    surfaceContainerLow: cardBg,
    surfaceContainer: micaBase,
    surfaceContainerHigh: controlBg,
    surfaceContainerHighest: controlHover,
    outline: strongStroke,
    outlineVariant: stroke,
    shadow: Colors.black.withValues(alpha: isDark ? 0.45 : 0.12),
  );

  final resolvedFontFamily = fontFamily ?? 'Segoe UI Variable Text';
  const fontFallback = [
    'Segoe UI',
    'Microsoft YaHei UI',
    'Microsoft YaHei',
    'MI_Sans_Regular',
  ];

  final cardShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(8),
    side: BorderSide(color: stroke, width: 1),
  );

  final controlShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(4),
    side: BorderSide(color: stroke, width: 1),
  );

  final baseTheme = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: layerBg,
    canvasColor: layerBg,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    hoverColor: isDark
        ? Colors.white.withValues(alpha: 0.055)
        : Colors.black.withValues(alpha: 0.038),
    focusColor: winPrimary.withValues(alpha: 0.16),
    visualDensity: VisualDensity.compact,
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
      thickness: 1,
      space: 1,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: layerBg,
      foregroundColor: textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: textTheme.titleLarge?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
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
      backgroundColor: isDark ? const Color(0xFF2B2B2B) : Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shadowColor: Colors.black.withValues(alpha: isDark ? 0.55 : 0.18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: strongStroke.withValues(alpha: 0.7), width: 1),
      ),
      titleTextStyle: textTheme.titleMedium?.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: textPrimary,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: isDark ? const Color(0xFF2B2B2B) : Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
        side: BorderSide(color: stroke, width: 1),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: isDark ? const Color(0xFF2C2C2C) : const Color(0xFFF9F9F9),
      surfaceTintColor: Colors.transparent,
      elevation: 6,
      shadowColor: Colors.black.withValues(alpha: isDark ? 0.45 : 0.14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: stroke, width: 1),
      ),
    ),
    menuTheme: MenuThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(
          isDark ? const Color(0xFF2C2C2C) : const Color(0xFFF9F9F9),
        ),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(6),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(4)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(color: stroke, width: 1),
          ),
        ),
      ),
    ),
    menuButtonTheme: MenuButtonThemeData(
      style: ButtonStyle(
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
        minimumSize: const WidgetStatePropertyAll(Size(0, 34)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        elevation: const WidgetStatePropertyAll(0),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return isDark
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.black.withValues(alpha: 0.06);
          }
          if (states.contains(WidgetState.pressed)) {
            return winPrimary.withValues(alpha: 0.85);
          }
          if (states.contains(WidgetState.hovered)) {
            return winPrimary.withValues(alpha: 0.92);
          }
          return winPrimary;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return textSecondary.withValues(alpha: 0.5);
          }
          return winOnPrimary;
        }),
        minimumSize: const WidgetStatePropertyAll(Size(64, 34)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        elevation: const WidgetStatePropertyAll(0),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered)) return controlHover;
          return controlBg;
        }),
        foregroundColor: WidgetStatePropertyAll(textPrimary),
        minimumSize: const WidgetStatePropertyAll(Size(64, 34)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        ),
        shape: WidgetStatePropertyAll(controlShape),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered)) {
            return isDark
                ? Colors.white.withValues(alpha: 0.06)
                : Colors.black.withValues(alpha: 0.035);
          }
          return controlBg;
        }),
        foregroundColor: WidgetStatePropertyAll(textPrimary),
        minimumSize: const WidgetStatePropertyAll(Size(64, 34)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        ),
        side: WidgetStatePropertyAll(BorderSide(color: strongStroke, width: 1)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(48, 32)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      elevation: 2,
      highlightElevation: 2,
      backgroundColor: cardBg,
      foregroundColor: textPrimary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(color: stroke, width: 1),
      ),
      sizeConstraints: const BoxConstraints.tightFor(width: 40, height: 40),
    ),
    chipTheme: baseTheme.chipTheme.copyWith(
      backgroundColor: controlBg,
      selectedColor: scheme.secondaryContainer,
      side: BorderSide(color: stroke, width: 1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      labelStyle: textTheme.bodySmall?.copyWith(color: textPrimary),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: controlBg,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: BorderSide(color: stroke, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: BorderSide(color: stroke, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: BorderSide(color: winPrimary, width: 1.5),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return textSecondary.withValues(alpha: 0.4);
        }
        if (states.contains(WidgetState.selected)) {
          return winOnPrimary;
        }
        return textSecondary;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return states.contains(WidgetState.disabled)
              ? winPrimary.withValues(alpha: 0.35)
              : winPrimary;
        }
        return Colors.transparent;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return Colors.transparent;
        return strongStroke;
      }),
      trackOutlineWidth: const WidgetStatePropertyAll(1),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
      side: BorderSide(color: strongStroke, width: 1.2),
    ),
    sliderTheme: SliderThemeData(
      trackHeight: 4,
      activeTrackColor: winPrimary,
      inactiveTrackColor: strongStroke.withValues(alpha: 0.6),
      thumbColor: winPrimary,
      overlayColor: winPrimary.withValues(alpha: 0.14),
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
      overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
      showValueIndicator: ShowValueIndicator.onDrag,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: winPrimary,
      linearTrackColor: stroke,
      linearMinHeight: 3,
    ),
    tabBarTheme: TabBarThemeData(
      dividerColor: stroke,
      indicatorColor: winPrimary,
      indicatorSize: TabBarIndicatorSize.label,
      labelColor: textPrimary,
      unselectedLabelColor: textSecondary,
      labelStyle: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
      unselectedLabelStyle: textTheme.bodyMedium,
    ),
    listTileTheme: ListTileThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      dense: true,
      iconColor: textSecondary,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: isDark ? const Color(0xFF333333) : const Color(0xFFFDFDFD),
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: textPrimary),
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(color: stroke, width: 1),
      ),
    ),
    tooltipTheme: TooltipThemeData(
      waitDuration: const Duration(milliseconds: 450),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF303030) : const Color(0xFFFDFDFD),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: stroke, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.12),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      textStyle: textTheme.bodySmall?.copyWith(color: textPrimary),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    ),
    scrollbarTheme: ScrollbarThemeData(
      thickness: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.dragged)) {
          return 6;
        }
        return 3;
      }),
      radius: const Radius.circular(4),
      thumbColor: WidgetStateProperty.resolveWith((states) {
        final alpha = states.contains(WidgetState.hovered) ? 0.55 : 0.32;
        return (isDark ? Colors.white : Colors.black).withValues(alpha: alpha);
      }),
      crossAxisMargin: 2,
    ),
  );
}
