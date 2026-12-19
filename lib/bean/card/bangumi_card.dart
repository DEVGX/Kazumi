import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:kazumi/bean/card/network_img_layer.dart';
import 'package:kazumi/modules/bangumi/bangumi_item.dart';
import 'package:kazumi/utils/win11_theme.dart';

// 视频卡片 - 垂直布局
class BangumiCardV extends StatefulWidget {
  const BangumiCardV({super.key, required this.bangumiItem});

  final BangumiItem bangumiItem;

  @override
  State<BangumiCardV> createState() => _BangumiCardVState();
}

class _BangumiCardVState extends State<BangumiCardV> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isAppleTv = Platform.isWindows;
    if (!isAppleTv) {
      return Card(
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        margin: EdgeInsets.zero,
        child: InkWell(
          onTap: () =>
              context.pushNamed('/info/', arguments: widget.bangumiItem),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 0.65,
                child: LayoutBuilder(
                  builder: (context, constraints) => Hero(
                    transitionOnUserGestures: true,
                    flightShuttleBuilder:
                        NetworkImgLayer.heroFlightShuttleBuilder,
                    tag: widget.bangumiItem.id,
                    child: NetworkImgLayer(
                      src: widget.bangumiItem.images['large'] ?? '',
                      width: constraints.maxWidth,
                      height: constraints.maxHeight,
                    ),
                  ),
                ),
              ),
              BangumiContent(bangumiItem: widget.bangumiItem),
            ],
          ),
        ),
      );
    }

    final isDark = AppleTvColors.isDark(context);
    final rating = widget.bangumiItem.ratingScore;
    final titleColor = _hovered
        ? AppleTvColors.textPrimary(context)
        : AppleTvColors.textPrimary(context)
            .withValues(alpha: isDark ? 0.86 : 0.90);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => context.pushNamed('/info/', arguments: widget.bangumiItem),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 0.65,
              child: AnimatedScale(
                scale: _hovered ? 1.045 : 1.0,
                duration: const Duration(milliseconds: 210),
                curve: Curves.easeOutCubic,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 210),
                  curve: Curves.easeOutCubic,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _hovered
                          ? AppleTvColors.specularHighlight(context)
                          : AppleTvColors.glassBorder(context),
                      width: _hovered ? 1.4 : 0.7,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: _hovered
                              ? (isDark ? 0.62 : 0.24)
                              : (isDark ? 0.30 : 0.08),
                        ),
                        blurRadius: _hovered ? 24 : 10,
                        offset: Offset(0, _hovered ? 12 : 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        LayoutBuilder(
                          builder: (context, constraints) => Hero(
                            transitionOnUserGestures: true,
                            flightShuttleBuilder:
                                NetworkImgLayer.heroFlightShuttleBuilder,
                            tag: widget.bangumiItem.id,
                            child: NetworkImgLayer(
                              src: widget.bangumiItem.images['large'] ?? '',
                              width: constraints.maxWidth,
                              height: constraints.maxHeight,
                              borderRadius: BorderRadius.zero,
                            ),
                          ),
                        ),
                        if (rating > 0)
                          Positioned(
                            top: 8,
                            right: 8,
                            child: AnimatedOpacity(
                              duration: const Duration(milliseconds: 160),
                              opacity: _hovered ? 1.0 : 0.0,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.68),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color:
                                        Colors.white.withValues(alpha: 0.18),
                                    width: 0.7,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.star_rounded,
                                      size: 11,
                                      color: Color(0xFFFFD60A),
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      rating.toStringAsFixed(1),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Text(
                  widget.bangumiItem.nameCn,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.28,
                    fontWeight: _hovered ? FontWeight.w700 : FontWeight.w500,
                    color: titleColor,
                    letterSpacing: -0.1,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BangumiContent extends StatelessWidget {
  const BangumiContent({super.key, required this.bangumiItem});

  final BangumiItem bangumiItem;

  @override
  Widget build(BuildContext context) {
    final ts = MediaQuery.textScalerOf(context);

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(5, 3, 5, 1),
        child: LayoutBuilder(builder: (context, constraints) {
          final style = DefaultTextStyle.of(context).style.copyWith(
            fontWeight: FontWeight.w500,
            letterSpacing: 0.3,
          );
          final textScaler = ts.clamp(maxScaleFactor: 1.1);
          final painter = TextPainter(
            text: TextSpan(text: bangumiItem.nameCn, style: style),
            textDirection: Directionality.of(context),
            textScaler: textScaler,
          );
          final lines = (constraints.maxHeight / painter.preferredLineHeight)
              .floor()
              .clamp(1, 3);
          painter.dispose();
          return Text(
            bangumiItem.nameCn,
            textAlign: TextAlign.start,
            style: style,
            textScaler: textScaler,
            maxLines: lines,
            overflow: TextOverflow.ellipsis,
          );
        }),
      ),
    );
  }
}
