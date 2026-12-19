import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:kazumi/bean/appbar/apple_tv_shell_chrome.dart';
import 'package:kazumi/bean/appbar/win11_shell_chrome.dart';
import 'package:kazumi/bean/widget/embedded_native_control_area.dart';
import 'package:kazumi/services/platform/desktop_window_config.dart';
import 'package:kazumi/utils/win11_theme.dart';
import 'package:window_manager/window_manager.dart';
import 'package:kazumi/utils/device.dart';

class SysAppBar extends StatelessWidget implements PreferredSizeWidget {
  final double? toolbarHeight;
  final Widget? title;
  final Color? backgroundColor;
  final List<Widget>? actions;
  final Widget? leading;
  final bool needTopOffset;

  const SysAppBar({
    super.key,
    this.toolbarHeight,
    this.title,
    this.backgroundColor,
    this.actions,
    this.leading,
    this.needTopOffset = true,
  });

  @override
  Widget build(BuildContext context) {
    final desktop = isDesktop();
    final insideWin11Shell = Win11ShellScope.isInside(context);
    final isAppleTv = Platform.isWindows;
    final appBarActions = <Widget>[...?actions];
    if (desktop) {
      if (!DesktopWindowConfig.showWindowButton && !insideWin11Shell) {
        if (Platform.isWindows) {
          appBarActions.add(
            Align(
              alignment: Alignment.topCenter,
              child: Win11CaptionButtons(height: preferredSize.height),
            ),
          );
        } else {
          appBarActions.add(CloseButton(onPressed: () => windowManager.close()));
          appBarActions.add(const SizedBox(width: 8));
        }
      } else {
        appBarActions.add(const SizedBox(width: 8));
      }
    }

    final impliesDismiss = ModalRoute.of(context)?.impliesAppBarDismissal ?? false;
    final Widget? appBarLeading;
    if (leading != null) {
      if (isAppleTv && leading is BackButton) {
        final back = leading as BackButton;
        appBarLeading = Center(
          child: AppleLiquidGlassBackButton(
            onPressed: back.onPressed ?? () => context.maybePop(),
          ),
        );
      } else {
        appBarLeading = leading;
      }
    } else if (impliesDismiss) {
      appBarLeading = isAppleTv
          ? Center(
              child: AppleLiquidGlassBackButton(
                onPressed: () => context.maybePop(),
              ),
            )
          : IconButton(
              onPressed: () => context.maybePop(),
              icon: const Icon(Icons.arrow_back),
            );
    } else {
      appBarLeading = null;
    }

    final bar = AppBar(
      toolbarHeight: preferredSize.height,
      scrolledUnderElevation: 0.0,
      surfaceTintColor: Colors.transparent,
      title: title != null
          ? EmbeddedNativeControlArea(
              requireOffset: needTopOffset,
              child: title!,
            )
          : null,
      centerTitle: Platform.isIOS,
      leadingWidth: isAppleTv && appBarLeading != null ? 60 : null,
      actions: appBarActions.map((action) {
        return EmbeddedNativeControlArea(
          requireOffset: needTopOffset,
          child: action,
        );
      }).toList(),
      leading: appBarLeading != null
          ? EmbeddedNativeControlArea(
              requireOffset: needTopOffset,
              child: appBarLeading,
            )
          : null,
      backgroundColor: isAppleTv && !insideWin11Shell
          ? Colors.transparent
          : backgroundColor,
      automaticallyImplyLeading: false,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness:
            Theme.of(context).brightness == Brightness.light
            ? Brightness.dark
            : Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
      ),
    );

    if (isAppleTv && !insideWin11Shell) {
      final isDark = AppleTvColors.isDark(context);
      final highContrast = MediaQuery.highContrastOf(context);
      final surface = DecoratedBox(
        decoration: BoxDecoration(
          color: highContrast
              ? AppleTvColors.canvas(context)
              : (isDark
                  ? const Color(0xFF0A0A0C).withValues(alpha: 0.72)
                  : AppleTvColors.lightCanvas.withValues(alpha: 0.78)),
          border: Border(
            bottom: BorderSide(
              color: AppleTvColors.glassBorder(context),
              width: 0.7,
            ),
          ),
        ),
        child: bar,
      );
      return GestureDetector(
        onPanStart: desktop ? (_) => windowManager.startDragging() : null,
        child: highContrast
            ? surface
            : ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                  child: surface,
                ),
              ),
      );
    }

    return GestureDetector(
      onPanStart: desktop ? (_) => windowManager.startDragging() : null,
      child: bar,
    );
  }

  @override
  Size get preferredSize {
    // Reserve space for native macOS window controls.
    final topOffset =
        Platform.isMacOS &&
            needTopOffset &&
            DesktopWindowConfig.showWindowButton
        ? 22.0
        : 0.0;
    return Size.fromHeight((toolbarHeight ?? kToolbarHeight) + topOffset);
  }
}
