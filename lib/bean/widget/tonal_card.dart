import 'dart:io';
import 'package:flutter/material.dart';
import 'package:kazumi/utils/win11_theme.dart';

const double tonalCardRadius = 16;

class TonalCard extends StatelessWidget {
  const TonalCard({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final isAppleTv = Platform.isWindows;
    return Material(
      color: isAppleTv
          ? AppleTvColors.cardBg(context)
          : Theme.of(context).colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(isAppleTv ? 16 : tonalCardRadius),
        side: isAppleTv
            ? BorderSide(color: AppleTvColors.glassBorder(context), width: 0.8)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );
  }
}
