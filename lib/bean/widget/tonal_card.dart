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
    final isWin11 = Platform.isWindows;
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(isWin11 ? 8 : tonalCardRadius),
        side: isWin11
            ? BorderSide(color: Win11Colors.stroke(context), width: 1)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );
  }
}
