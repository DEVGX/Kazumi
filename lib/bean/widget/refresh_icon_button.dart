import 'dart:io';
import 'package:flutter/material.dart';

import 'package:kazumi/bean/widget/loading_indicator.dart';
import 'package:kazumi/utils/win11_theme.dart';

/// Tonal refresh button that turns into a [LoadingIndicator] while loading.
class RefreshIconButton extends StatelessWidget {
  const RefreshIconButton({
    super.key,
    required this.loading,
    required this.onPressed,
    required this.tooltip,
    required this.loadingLabel,
  });

  final bool loading;
  final VoidCallback onPressed;
  final String tooltip;
  final String loadingLabel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isAppleTv = Platform.isWindows;
    final bg = isAppleTv ? AppleTvColors.controlFill(context) : colors.surfaceContainer;
    return IconButton(
      tooltip: loading ? loadingLabel : tooltip,
      onPressed: loading ? null : onPressed,
      style: IconButton.styleFrom(
        minimumSize: const Size(38, 38),
        backgroundColor: bg,
        disabledBackgroundColor: bg,
        foregroundColor: isAppleTv
            ? AppleTvColors.textPrimary(context)
            : colors.onSurfaceVariant,
        disabledForegroundColor: colors.primary,
        shape: const CircleBorder(),
        side: isAppleTv
            ? BorderSide(color: AppleTvColors.glassBorder(context), width: 0.7)
            : BorderSide.none,
      ),
      icon: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 180),
        child: loading
            ? LoadingIndicator(
                key: const ValueKey('loading'),
                size: 18,
                color: colors.primary,
                semanticsLabel: loadingLabel,
              )
            : const Icon(
                Icons.refresh_rounded,
                key: ValueKey('refresh'),
                size: 20,
              ),
      ),
    );
  }
}
