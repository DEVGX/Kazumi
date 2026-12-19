import 'dart:io';
import 'package:flutter/material.dart';
import 'package:kazumi/plugins/api_rule_config.dart';
import 'package:kazumi/utils/apple_squircle.dart';
import 'package:kazumi/utils/win11_theme.dart';

abstract final class RuleModeText {
  static const xpath = 'XPath';
  static const api = 'API';

  static String labelOf(String mode) =>
      RuleMode.normalize(mode) == RuleMode.api ? api : xpath;

  static String summary({
    required String searchMode,
    required String chapterMode,
    String? host,
  }) =>
      [
        if (host != null && host.isNotEmpty) host,
        '搜索 ${labelOf(searchMode)}',
        '选集 ${labelOf(chapterMode)}',
      ].join(' · ');
}

class RulePageIntro extends StatelessWidget {
  const RulePageIntro({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    this.actions = const [],
  });

  final String title;
  final String description;
  final IconData icon;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    if (Platform.isWindows) {
      return DecoratedBox(
        decoration: ShapeDecoration(
          color: AppleTvColors.cardBg(context),
          shape: AppleSquircleBorder.circular(
            18,
            side: BorderSide(
              color: AppleTvColors.glassBorder(context),
              width: 0.7,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: ShapeDecoration(
                      color: const Color(0xFFFF9F0A),
                      shape: AppleSquircleBorder.circular(11),
                    ),
                    alignment: Alignment.center,
                    child: Icon(icon, size: 22, color: Colors.white),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                            color: AppleTvColors.textPrimary(context),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          description,
                          style: TextStyle(
                            fontSize: 13.5,
                            color: AppleTvColors.textSecondary(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (actions.isNotEmpty) ...[
                const SizedBox(height: 18),
                Wrap(spacing: 10, runSpacing: 10, children: actions),
              ],
            ],
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Text(title,
                  style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.onPrimaryContainer)),
            ),
            const SizedBox(width: 16),
            Icon(icon, size: 32, color: colors.onPrimaryContainer),
          ]),
          const SizedBox(height: 8),
          Text(description,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: colors.onPrimaryContainer)),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 20),
            Wrap(spacing: 8, runSpacing: 8, children: actions),
          ],
        ],
      ),
    );
  }
}

class RuleSection extends StatelessWidget {
  const RuleSection({
    super.key,
    required this.title,
    required this.child,
    this.description,
    this.icon,
  });

  final String title;
  final String? description;
  final IconData? icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isAppleTv = Platform.isWindows;
    return Material(
      color: isAppleTv
          ? AppleTvColors.cardBg(context)
          : theme.colorScheme.surfaceContainerLow,
      shape: isAppleTv
          ? AppleSquircleBorder.circular(
              16,
              side: BorderSide(
                color: AppleTvColors.glassBorder(context),
                width: 0.7,
              ),
            )
          : RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              if (icon != null) ...[
                Icon(icon,
                    size: isAppleTv ? 19 : 24,
                    color: isAppleTv
                        ? AppleTvColors.accentText(context)
                        : theme.colorScheme.primary),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontSize: isAppleTv ? 17 : null,
                    fontWeight: FontWeight.w700,
                    letterSpacing: isAppleTv ? -0.2 : null,
                  ),
                ),
              ),
            ]),
            if (description != null) ...[
              const SizedBox(height: 4),
              Text(
                description!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isAppleTv
                      ? AppleTvColors.textSecondary(context)
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            SizedBox(height: isAppleTv ? 18 : 24),
            child,
          ],
        ),
      ),
    );
  }
}

InputDecoration ruleInputDecoration(BuildContext context,
    {String? label, String? hint, Widget? prefix, Widget? suffix}) {
  final colors = Theme.of(context).colorScheme;
  final isAppleTv = Platform.isWindows;
  if (isAppleTv) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(11),
      borderSide: BorderSide(
        color: AppleTvColors.glassBorder(context),
        width: 0.7,
      ),
    );
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: prefix,
      suffixIcon: suffix,
      filled: true,
      fillColor: AppleTvColors.controlFill(context),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: BorderSide(
          color: AppleTvColors.accentFill(context),
          width: 1.4,
        ),
      ),
    );
  }
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: prefix,
    suffixIcon: suffix,
    filled: true,
    fillColor: colors.surfaceContainerHighest,
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
    border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
    enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
    focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: colors.primary, width: 2)),
  );
}
