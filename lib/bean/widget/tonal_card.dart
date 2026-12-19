import 'dart:io';
import 'package:flutter/material.dart';
import 'package:kazumi/utils/apple_squircle.dart';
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
      shape: isAppleTv
          ? AppleSquircleBorder.circular(
              14,
              side: BorderSide(
                color: AppleTvColors.glassBorder(context),
                width: 0.7,
              ),
            )
          : RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(tonalCardRadius),
            ),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );
  }
}
