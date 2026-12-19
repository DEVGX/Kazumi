import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:kazumi/bean/card/network_img_layer.dart';
import 'package:kazumi/modules/bangumi/bangumi_item.dart';
import 'package:kazumi/utils/apple_squircle.dart';
import 'package:kazumi/utils/win11_theme.dart';

class BangumiTimelineCard extends StatefulWidget {
  const BangumiTimelineCard({
    super.key,
    required this.bangumiItem,
    required this.showRating,
    required this.onTap,
    this.isWatching = false,
    this.compact = false,
  });

  final BangumiItem bangumiItem;
  final bool showRating;
  final bool isWatching;
  final bool compact;
  final VoidCallback onTap;

  static final _episodePattern =
      RegExp(r'^\s*([1-9]\d*)\s*[话話集](?=\s*(?:[/／]|$))');

  static const _contentPadding = 12.0;
  static const _cornerRadius = 28.0;
  static const _titleFontSize = 15.5;
  static const _titleLineHeight = 1.4;
  static const _labelFontSize = 12.0;
  static const _labelLineHeight = 4 / 3;
  static const _metadataGap = 6.0;
  static const _footerGap = 10.0;
  static const _ratingIconSize = 14.0;
  static const _ratingPadding =
      EdgeInsets.symmetric(horizontal: 9, vertical: 4);

  // Shared by the grid and card to keep their text-scaled heights in sync.
  static double heightFor(TextScaler scaler, {bool compact = false}) {
    final titleHeight = scaler.scale(_titleFontSize) * _titleLineHeight * 2;
    final labelHeight = scaler.scale(_labelFontSize) * _labelLineHeight;
    final footerHeight =
        math.max(_ratingIconSize, labelHeight) + _ratingPadding.vertical;
    final contentHeight = math.max(
      compact ? 120.0 : 132.0,
      titleHeight + _metadataGap + labelHeight + _footerGap + footerHeight,
    );
    return _contentPadding * 2 + contentHeight;
  }

  @override
  State<BangumiTimelineCard> createState() => _BangumiTimelineCardState();
}

class _BangumiTimelineCardState extends State<BangumiTimelineCard> {
  bool _hovered = false;

  String _supportingText(String title) {
    final episodes =
        BangumiTimelineCard._episodePattern.firstMatch(widget.bangumiItem.info);
    final tags = widget.bangumiItem.metaTags.isNotEmpty
        ? widget.bangumiItem.metaTags
        : widget.bangumiItem.tags.map((tag) => tag.name);
    final metadata = <String>[
      if (episodes != null) '${episodes.group(1)} 话',
      ...tags
          .map((name) => name.trim())
          .where((name) => name.isNotEmpty)
          .toSet(),
    ];
    if (metadata.isNotEmpty) return metadata.take(3).join(' · ');
    final originalName = widget.bangumiItem.name.trim();
    return originalName != title ? originalName : '';
  }

  @override
  Widget build(BuildContext context) {
    final isAppleTv = Platform.isWindows;
    final isDark = AppleTvColors.isDark(context);
    final cardColor = isAppleTv
        ? (_hovered
            ? (isDark ? const Color(0xFF252528) : const Color(0xFFFFFFFF))
            : AppleTvColors.cardBg(context))
        : Theme.of(context).colorScheme.surfaceContainerLow;

    final cardShape = isAppleTv
        ? AppleSquircleBorder.circular(
            16,
            side: BorderSide(
              color: _hovered
                  ? AppleTvColors.specularHighlight(context)
                  : AppleTvColors.glassBorder(context),
              width: _hovered ? 1.0 : 0.7,
            ),
          )
        : const RoundedRectangleBorder(
            borderRadius:
                BorderRadius.all(Radius.circular(BangumiTimelineCard._cornerRadius)),
          );

    final body = Semantics(
      button: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        decoration: ShapeDecoration(
          color: cardColor,
          shape: cardShape,
          shadows: isAppleTv && _hovered
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.5 : 0.12),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          shape: cardShape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            customBorder: cardShape,
            child: SizedBox(
              height: BangumiTimelineCard.heightFor(
                MediaQuery.textScalerOf(context),
                compact: widget.compact,
              ),
              child: Padding(
                padding:
                    const EdgeInsets.all(BangumiTimelineCard._contentPadding),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildCover(context, isAppleTv),
                    SizedBox(width: widget.compact ? 12 : 16),
                    Expanded(child: _buildDetails(context, isAppleTv)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (!isAppleTv) return body;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: body,
    );
  }

  Widget _buildDetails(BuildContext context, bool isAppleTv) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final translatedName = widget.bangumiItem.nameCn.trim();
    final title = translatedName.isNotEmpty
        ? translatedName
        : widget.bangumiItem.name.trim();
    final supportingText = _supportingText(title);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(
            color: colors.onSurface,
            fontSize: BangumiTimelineCard._titleFontSize,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
            height: BangumiTimelineCard._titleLineHeight,
          ),
        ),
        if (supportingText.isNotEmpty) ...[
          const SizedBox(height: BangumiTimelineCard._metadataGap),
          Text(
            supportingText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: isAppleTv
                  ? AppleTvColors.textSecondary(context)
                  : colors.onSurfaceVariant,
              fontSize: BangumiTimelineCard._labelFontSize,
              height: BangumiTimelineCard._labelLineHeight,
            ),
          ),
        ],
        if (widget.showRating || widget.isWatching) ...[
          const Spacer(),
          const SizedBox(height: BangumiTimelineCard._footerGap),
          Row(
            children: [
              if (widget.showRating)
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: _buildRating(context, isAppleTv),
                  ),
                )
              else
                const Spacer(),
              if (widget.isWatching) ...[
                if (widget.showRating) const SizedBox(width: 8),
                isAppleTv
                    ? Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppleTvColors.accentFill(context)
                              .withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.bookmark_rounded,
                              size: 13,
                              color: AppleTvColors.accentText(context),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '在看',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppleTvColors.accentText(context),
                              ),
                            ),
                          ],
                        ),
                      )
                    : Tooltip(
                        message: '正在追',
                        child: Icon(Icons.bookmark_rounded,
                            size: 20, color: colors.primary),
                      ),
              ],
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildCover(BuildContext context, bool isAppleTv) {
    final colors = Theme.of(context).colorScheme;
    final imageUrl = widget.bangumiItem.images['large'] ?? '';
    return ExcludeSemantics(
      child: SizedBox(
        width: widget.compact ? 80 : 88,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final art = imageUrl.isEmpty
                ? ColoredBox(
                    color: colors.surfaceContainerHighest,
                    child: Center(
                      child: Icon(Icons.movie_outlined,
                          color: colors.onSurfaceVariant),
                    ),
                  )
                : NetworkImgLayer(
                    src: imageUrl,
                    width: constraints.maxWidth,
                    height: constraints.maxHeight,
                    borderRadius: BorderRadius.zero,
                  );
            return Hero(
              tag: widget.bangumiItem.id,
              transitionOnUserGestures: true,
              child: isAppleTv
                  ? AppleSquircleClip(radius: 10, child: art)
                  : ClipRRect(
                      borderRadius: const BorderRadius.all(
                        Radius.circular(
                          BangumiTimelineCard._cornerRadius -
                              BangumiTimelineCard._contentPadding,
                        ),
                      ),
                      child: art,
                    ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildRating(BuildContext context, bool isAppleTv) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final labelStyle = theme.textTheme.labelMedium?.copyWith(
      fontSize: BangumiTimelineCard._labelFontSize,
      height: BangumiTimelineCard._labelLineHeight,
    );
    if (widget.bangumiItem.ratingScore <= 0) {
      return Text('暂无评分',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: labelStyle?.copyWith(color: colors.onSurfaceVariant));
    }
    final score = widget.bangumiItem.ratingScore.toStringAsFixed(1);
    return Semantics(
      label: '评分 $score',
      excludeSemantics: true,
      child: Container(
        padding: BangumiTimelineCard._ratingPadding,
        decoration: ShapeDecoration(
          color: isAppleTv
              ? AppleTvColors.controlFill(context)
              : colors.secondaryContainer,
          shape: const StadiumBorder(),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.star_rounded,
              size: BangumiTimelineCard._ratingIconSize,
              color: isAppleTv
                  ? const Color(0xFFFFD60A)
                  : colors.onSecondaryContainer,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                score,
                maxLines: 1,
                style: labelStyle?.copyWith(
                  color: isAppleTv
                      ? AppleTvColors.textPrimary(context)
                      : colors.onSecondaryContainer,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
