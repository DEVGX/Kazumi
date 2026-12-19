import 'dart:async';
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:kazumi/bean/appbar/win11_shell_chrome.dart';
import 'package:kazumi/bean/card/network_img_layer.dart';
import 'package:kazumi/modules/bangumi/bangumi_item.dart';
import 'package:kazumi/services/network/anime_banner_service.dart';
import 'package:kazumi/utils/apple_squircle.dart';
import 'package:kazumi/utils/win11_theme.dart';
import 'package:window_manager/window_manager.dart';

class AppleTvNavDestination {
  const AppleTvNavDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Reusable Liquid Glass surface for the floating functional layer only
/// (navigation bars, toolbars, back buttons, player transport controls).
///
/// Uses a refined optical border and optional subtle top sheen on wide bars
/// so small circular/pill buttons never display a thick white horizontal bar.
class AppleLiquidGlassSurface extends StatelessWidget {
  const AppleLiquidGlassSurface({
    super.key,
    required this.child,
    this.borderRadius,
    this.circular = false,
    this.blurSigma = 26,
    this.overMedia = false,
    this.showTopSheen = false,
    this.padding = EdgeInsets.zero,
    this.shadowOpacity,
  });

  final Widget child;
  final double? borderRadius;
  final bool circular;
  final double blurSigma;
  final bool overMedia;
  final bool showTopSheen;
  final EdgeInsetsGeometry padding;
  final double? shadowOpacity;

  @override
  Widget build(BuildContext context) {
    final isDark = AppleTvColors.isDark(context);
    final highContrast = MediaQuery.highContrastOf(context);
    final useDarkGlass = overMedia || isDark;
    final radius = borderRadius ?? 999.0;

    final borderSide = BorderSide(
      color: highContrast
          ? Colors.white.withValues(alpha: 0.48)
          : (useDarkGlass
              ? Colors.white.withValues(alpha: overMedia ? 0.16 : 0.13)
              : Colors.black.withValues(alpha: 0.08)),
      width: highContrast ? 1.2 : 0.65,
    );

    final ShapeBorder shape = circular
        ? CircleBorder(side: borderSide)
        : (radius >= 900
            ? StadiumBorder(side: borderSide)
            : AppleSquircleBorder.circular(radius, side: borderSide));

    final gradient = highContrast
        ? null
        : LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: useDarkGlass
                ? [
                    Colors.white.withValues(alpha: overMedia ? 0.14 : 0.11),
                    const Color(0xFF1A1A1E)
                        .withValues(alpha: overMedia ? 0.54 : 0.68),
                  ]
                : [
                    Colors.white.withValues(alpha: 0.84),
                    Colors.white.withValues(alpha: 0.64),
                  ],
          );

    final decorated = DecoratedBox(
      decoration: ShapeDecoration(
        color: highContrast
            ? (useDarkGlass ? const Color(0xFF1C1C1E) : Colors.white)
            : null,
        gradient: gradient,
        shape: shape,
        shadows: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: shadowOpacity ?? (useDarkGlass ? 0.36 : 0.09),
            ),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Whisper-thin sheen strictly for wide bars (nav pill / player bar).
          if (showTopSheen && !circular && !highContrast)
            Positioned(
              left: 20,
              right: 20,
              top: 0.5,
              child: IgnorePointer(
                child: Container(
                  height: 0.6,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.0),
                        Colors.white.withValues(
                          alpha: useDarkGlass ? 0.22 : 0.55,
                        ),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          Padding(padding: padding, child: child),
        ],
      ),
    );

    if (highContrast) return decorated;

    if (circular) {
      return ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: decorated,
        ),
      );
    }
    if (radius >= 900) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: decorated,
        ),
      );
    }
    return AppleSquircleClip(
      radius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: decorated,
      ),
    );
  }
}

/// Prominent floating circular Liquid Glass back button for secondary routes.
class AppleLiquidGlassBackButton extends StatefulWidget {
  const AppleLiquidGlassBackButton({
    super.key,
    required this.onPressed,
    this.overMedia = false,
    this.tooltip = '返回',
  });

  final VoidCallback onPressed;
  final bool overMedia;
  final String tooltip;

  @override
  State<AppleLiquidGlassBackButton> createState() =>
      _AppleLiquidGlassBackButtonState();
}

class _AppleLiquidGlassBackButtonState
    extends State<AppleLiquidGlassBackButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final useDark = widget.overMedia || AppleTvColors.isDark(context);
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final scale = _pressed && !disableMotion
        ? 0.93
        : (_hovered && !disableMotion ? 1.05 : 1.0);

    return Tooltip(
      message: widget.tooltip,
      waitDuration: const Duration(milliseconds: 350),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() {
          _hovered = false;
          _pressed = false;
        }),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: widget.onPressed,
          child: AnimatedScale(
            scale: scale,
            duration:
                disableMotion ? Duration.zero : const Duration(milliseconds: 140),
            curve: Curves.easeOutCubic,
            child: SizedBox(
              width: 38,
              height: 38,
              child: AppleLiquidGlassSurface(
                circular: true,
                blurSigma: 24,
                overMedia: widget.overMedia,
                shadowOpacity: _hovered ? 0.42 : 0.22,
                child: Icon(
                  Icons.chevron_left_rounded,
                  size: 24,
                  color: useDark ? Colors.white : const Color(0xFF1D1D1F),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Floating circular Liquid Glass icon button for toolbars and overlays.
class AppleLiquidGlassCircleButton extends StatefulWidget {
  const AppleLiquidGlassCircleButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onTap,
    this.size = 38,
    this.iconSize = 18,
    this.overMedia = false,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final double iconSize;
  final bool overMedia;

  @override
  State<AppleLiquidGlassCircleButton> createState() =>
      _AppleLiquidGlassCircleButtonState();
}

class _AppleLiquidGlassCircleButtonState
    extends State<AppleLiquidGlassCircleButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final useDark = widget.overMedia || AppleTvColors.isDark(context);
    final disableMotion = MediaQuery.disableAnimationsOf(context);

    return Tooltip(
      message: widget.tooltip,
      waitDuration: const Duration(milliseconds: 350),
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: AnimatedScale(
            scale: _hovered && enabled && !disableMotion ? 1.06 : 1.0,
            duration:
                disableMotion ? Duration.zero : const Duration(milliseconds: 140),
            curve: Curves.easeOutCubic,
            child: Opacity(
              opacity: enabled ? 1.0 : 0.42,
              child: SizedBox(
                width: widget.size,
                height: widget.size,
                child: AppleLiquidGlassSurface(
                  circular: true,
                  blurSigma: 24,
                  overMedia: widget.overMedia,
                  shadowOpacity: _hovered ? 0.40 : 0.20,
                  child: Icon(
                    widget.icon,
                    size: widget.iconSize,
                    color: useDark ? Colors.white : const Color(0xFF1D1D1F),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Floating Liquid Glass capsule button with vertically centered icon/label.
class AppleLiquidGlassPillButton extends StatefulWidget {
  const AppleLiquidGlassPillButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.overMedia = false,
    this.height = 38,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool overMedia;
  final double height;

  @override
  State<AppleLiquidGlassPillButton> createState() =>
      _AppleLiquidGlassPillButtonState();
}

class _AppleLiquidGlassPillButtonState
    extends State<AppleLiquidGlassPillButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final useDark = widget.overMedia || AppleTvColors.isDark(context);
    final fg = useDark ? Colors.white : const Color(0xFF1D1D1F);
    final disableMotion = MediaQuery.disableAnimationsOf(context);

    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _hovered && enabled && !disableMotion ? 1.03 : 1.0,
          duration:
              disableMotion ? Duration.zero : const Duration(milliseconds: 140),
          child: Opacity(
            opacity: enabled ? 1.0 : 0.42,
            child: SizedBox(
              height: widget.height,
              child: AppleLiquidGlassSurface(
                borderRadius: 999,
                blurSigma: 24,
                overMedia: widget.overMedia,
                shadowOpacity: _hovered ? 0.40 : 0.20,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(widget.icon, size: 17, color: fg),
                      const SizedBox(width: 7),
                    ],
                    Text(
                      widget.label,
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.0,
                        fontWeight: FontWeight.w600,
                        color: fg,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Apple TV floating top bar overlaid above edge-to-edge hero artwork.
class AppleTvTopBar extends StatelessWidget {
  const AppleTvTopBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelect,
    required this.onSearch,
    required this.onHistory,
    required this.onDownloads,
    required this.onRules,
    required this.onSettings,
    this.overMedia = false,
    this.height = 72,
  });

  final List<AppleTvNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onSearch;
  final VoidCallback onHistory;
  final VoidCallback onDownloads;
  final VoidCallback onRules;
  final VoidCallback onSettings;
  final bool overMedia;
  final double height;

  Future<void> _toggleMaximize() async {
    final maximized = await windowManager.isMaximized();
    if (maximized) {
      await windowManager.unmaximize();
    } else {
      await windowManager.maximize();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = overMedia || AppleTvColors.isDark(context);
    final compactWidth = MediaQuery.sizeOf(context).width < 1020;
    final fg = isDark ? Colors.white : AppleTvColors.textPrimary(context);

    return SizedBox(
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: isDark
                        ? [
                            Colors.black
                                .withValues(alpha: overMedia ? 0.56 : 0.72),
                            Colors.black.withValues(alpha: 0.0),
                          ]
                        : [
                            AppleTvColors.lightCanvas.withValues(alpha: 0.88),
                            AppleTvColors.lightCanvas.withValues(alpha: 0.0),
                          ],
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onPanStart: (_) => windowManager.startDragging(),
              onDoubleTap: _toggleMaximize,
              child: const SizedBox.expand(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 24),
            child: Row(
              children: [
                IgnorePointer(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppleSquircleClip(
                        radius: 7,
                        child: Image.asset(
                          'assets/images/logo/logo_rounded.png',
                          width: 24,
                          height: 24,
                          filterQuality: FilterQuality.medium,
                        ),
                      ),
                      if (!compactWidth) ...[
                        const SizedBox(width: 9),
                        Text(
                          'Kazumi',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.25,
                            color: fg,
                            shadows: overMedia
                                ? [
                                    Shadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.55),
                                      blurRadius: 8,
                                    ),
                                  ]
                                : null,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const Spacer(),
                AppleLiquidGlassCircleButton(
                  tooltip: '搜索',
                  icon: Icons.search_rounded,
                  overMedia: overMedia,
                  size: 38,
                  iconSize: 18,
                  onTap: onSearch,
                ),
                const SizedBox(width: 8),
                AppleLiquidGlassCircleButton(
                  tooltip: '历史记录',
                  icon: Icons.history_rounded,
                  overMedia: overMedia,
                  size: 38,
                  iconSize: 18,
                  onTap: onHistory,
                ),
                if (!compactWidth) ...[
                  const SizedBox(width: 8),
                  AppleLiquidGlassCircleButton(
                    tooltip: '离线下载',
                    icon: Icons.download_outlined,
                    overMedia: overMedia,
                    size: 38,
                    iconSize: 18,
                    onTap: onDownloads,
                  ),
                  const SizedBox(width: 8),
                  AppleLiquidGlassCircleButton(
                    tooltip: '规则管理',
                    icon: Icons.extension_outlined,
                    overMedia: overMedia,
                    size: 38,
                    iconSize: 18,
                    onTap: onRules,
                  ),
                ],
                const SizedBox(width: 8),
                AppleLiquidGlassCircleButton(
                  tooltip: '设置',
                  icon: Icons.tune_rounded,
                  overMedia: overMedia,
                  size: 38,
                  iconSize: 18,
                  onTap: onSettings,
                ),
                const SizedBox(width: 10),
                Container(
                  width: 1,
                  height: 18,
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.20)
                      : Colors.black.withValues(alpha: 0.14),
                ),
                const SizedBox(width: 2),
                Align(
                  alignment: Alignment.topCenter,
                  child: Win11CaptionButtons(height: height),
                ),
              ],
            ),
          ),
          AppleLiquidGlassSurface(
            borderRadius: 999,
            blurSigma: 28,
            overMedia: overMedia,
            showTopSheen: true,
            padding: const EdgeInsets.all(4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (int i = 0; i < destinations.length; i++)
                  _PillNavItem(
                    destination: destinations[i],
                    selected: i == selectedIndex,
                    compact: compactWidth,
                    overMedia: overMedia,
                    onTap: () => onSelect(i),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PillNavItem extends StatefulWidget {
  const _PillNavItem({
    required this.destination,
    required this.selected,
    required this.compact,
    required this.overMedia,
    required this.onTap,
  });

  final AppleTvNavDestination destination;
  final bool selected;
  final bool compact;
  final bool overMedia;
  final VoidCallback onTap;

  @override
  State<_PillNavItem> createState() => _PillNavItemState();
}

class _PillNavItemState extends State<_PillNavItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final useDark = widget.overMedia || AppleTvColors.isDark(context);
    final selected = widget.selected;

    final bg = selected
        ? (useDark ? Colors.white : const Color(0xFF1D1D1F))
        : _hovered
            ? (useDark
                ? Colors.white.withValues(alpha: 0.14)
                : Colors.black.withValues(alpha: 0.06))
            : Colors.transparent;
    final fg = selected
        ? (useDark ? Colors.black : Colors.white)
        : (useDark
            ? Colors.white.withValues(alpha: 0.90)
            : const Color(0xFF1D1D1F));

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(
            horizontal: widget.compact ? 12 : 18,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(999),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color:
                          Colors.black.withValues(alpha: useDark ? 0.28 : 0.14),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                selected
                    ? widget.destination.selectedIcon
                    : widget.destination.icon,
                size: 16,
                color: fg,
              ),
              const SizedBox(width: 6),
              Text(
                widget.destination.label,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.0,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: fg,
                  letterSpacing: -0.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Full-bleed edge-to-edge tvOS Watch Now Hero Banner.
///
/// Automatically fetches panoramic widescreen banner artwork from AniList /
/// Kitsu (no API key required). When a widescreen banner is found, it fills the
/// top viewport edge-to-edge without a redundant side poster; otherwise it
/// gracefully falls back to a softly blurred ambient backdrop with a sharp
/// right-hand portrait poster.
class AppleTvFullBleedHero extends StatefulWidget {
  const AppleTvFullBleedHero({
    super.key,
    required this.items,
    required this.onOpen,
  });

  final List<BangumiItem> items;
  final ValueChanged<BangumiItem> onOpen;

  @override
  State<AppleTvFullBleedHero> createState() => _AppleTvFullBleedHeroState();
}

class _AppleTvFullBleedHeroState extends State<AppleTvFullBleedHero> {
  int _index = 0;
  bool _hovered = false;
  Timer? _timer;
  final Map<int, String?> _banners = {};

  int get _count => widget.items.length.clamp(0, 5);

  @override
  void initState() {
    super.initState();
    _preloadBanners();
    _startAutoAdvance();
  }

  @override
  void didUpdateWidget(covariant AppleTvFullBleedHero oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_count > 0 && _index >= _count) {
      _index = 0;
    }
    _preloadBanners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _preloadBanners() {
    for (int i = 0; i < _count; i++) {
      final item = widget.items[i];
      if (_banners.containsKey(item.id)) continue;
      final cached = AnimeBannerService.instance.getCached(item.id);
      if (cached != null) {
        _banners[item.id] = cached;
        continue;
      }
      AnimeBannerService.instance.fetchBannerUrl(item).then((url) {
        if (!mounted) return;
        setState(() => _banners[item.id] = url);
      });
    }
  }

  void _startAutoAdvance() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 7), (_) {
      if (!mounted || _hovered || _count <= 1) return;
      setState(() => _index = (_index + 1) % _count);
    });
  }

  void _goTo(int next) {
    if (_count == 0) return;
    setState(() => _index = (next + _count) % _count);
    _startAutoAdvance();
  }

  @override
  Widget build(BuildContext context) {
    if (_count == 0) return const SizedBox.shrink();
    final item = widget.items[_index];
    final bannerUrl = _banners[item.id];
    final hasWideBanner = bannerUrl != null && bannerUrl.isNotEmpty;
    final posterUrl = item.images['large'] ?? '';
    final title = item.nameCn.trim().isNotEmpty ? item.nameCn : item.name;
    final originalName =
        item.name.trim() != title.trim() ? item.name.trim() : '';
    final metaLine = [
      if (originalName.isNotEmpty) originalName,
      if (item.airDate.trim().isNotEmpty) '${item.airDate.trim()} 首播',
    ].join('  ·  ');
    final rawSummary = item.summary.trim().replaceAll(RegExp(r'\s+'), ' ');
    final summary = rawSummary.isNotEmpty ? rawSummary : '暂无简介';
    final tags = item.tags
        .map((t) => t.name.trim())
        .where((name) => name.isNotEmpty)
        .take(2)
        .toList();
    final size = MediaQuery.sizeOf(context);
    final canvas = AppleTvColors.canvas(context);
    final isDark = AppleTvColors.isDark(context);
    // Keep a consistent silhouette with the floating right poster on EVERY slide
    // so switching between widescreen-matched and fallback items never jumps.
    final showSidePoster = size.width >= 820;
    // Integer logical pixel height avoids fractional DPR anti-alias 1px seams.
    final heroHeight = (size.height * 0.66).clamp(480.0, 600.0).roundToDouble();
    final posterHeight =
        (heroHeight - 210.0).clamp(250.0, 350.0).roundToDouble();
    final disableMotion = MediaQuery.disableAnimationsOf(context);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: ClipRect(
        child: SizedBox(
          width: double.infinity,
          height: heroHeight,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Widescreen panoramic banner (AniList/Kitsu) or richly blurred fallback.
              AnimatedSwitcher(
                duration: disableMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 600),
                child: hasWideBanner
                    ? SizedBox.expand(
                        key: ValueKey('wide_${item.id}_$bannerUrl'),
                        child: CachedNetworkImage(
                          imageUrl: bannerUrl,
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                          filterQuality: FilterQuality.high,
                          fadeInDuration: const Duration(milliseconds: 360),
                          errorWidget: (_, __, ___) => _fallbackBackdrop(
                            posterUrl,
                            size.width,
                            heroHeight,
                          ),
                        ),
                      )
                    : SizedBox.expand(
                        key: ValueKey('fallback_${item.id}'),
                        child: _fallbackBackdrop(
                          posterUrl,
                          size.width,
                          heroHeight,
                        ),
                      ),
              ),
              // Left-to-right cinema scrim for crisp white editorial copy.
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    stops: [0.0, 0.40, 0.72, 1.0],
                    colors: [
                      Color(0xDC000000),
                      Color(0x9C060608),
                      Color(0x42000000),
                      Color(0x28000000),
                    ],
                  ),
                ),
              ),
              // Smooth multi-stop ease-out bottom fade directly into the canvas.
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [
                      0.0,
                      0.20,
                      0.40,
                      0.56,
                      0.70,
                      0.82,
                      0.91,
                      0.97,
                      1.0,
                    ],
                    colors: [
                      Color(isDark ? 0x66000000 : 0x52000000),
                      const Color(0x00000000),
                      canvas.withValues(alpha: 0.04),
                      canvas.withValues(alpha: 0.16),
                      canvas.withValues(alpha: 0.42),
                      canvas.withValues(alpha: 0.74),
                      canvas.withValues(alpha: 0.94),
                      canvas,
                      canvas,
                    ],
                  ),
                ),
              ),
              // Solid bottom pixel cap guarantees ZERO 1px backdrop bleed seam.
              Positioned(
                left: 0,
                right: 0,
                bottom: -1,
                height: 16,
                child: ColoredBox(color: canvas),
              ),
              // Editorial foreground with fixed-height slots so slides align identically.
              Padding(
                padding: EdgeInsets.fromLTRB(
                  size.width >= 1100 ? 52 : 36,
                  96,
                  size.width >= 1100 ? 52 : 36,
                  84,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: disableMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 300),
                        switchInCurve: Curves.easeOutCubic,
                        child: Column(
                          key: ValueKey('hero_meta_${item.id}'),
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            // Slot 1: Uniform single-row badges.
                            SizedBox(
                              height: 28,
                              child: Row(
                                children: [
                                  const _HeroGlassPill(text: '今日推荐'),
                                  const SizedBox(width: 8),
                                  _HeroGlassPill(
                                    icon: item.ratingScore > 0
                                        ? Icons.star_rounded
                                        : null,
                                    iconColor: const Color(0xFFFFD60A),
                                    text: item.ratingScore > 0
                                        ? item.ratingScore.toStringAsFixed(1)
                                        : '暂无评分',
                                  ),
                                  for (final tag in tags) ...[
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: _HeroGlassPill(text: tag),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            // Slot 2: Title (max 2 lines, consistent anchor).
                            Text(
                              title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: size.width >= 1180 ? 42 : 34,
                                height: 1.1,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.9,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withValues(alpha: 0.52),
                                    blurRadius: 18,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Slot 3: Fixed single-line original title + air date.
                            SizedBox(
                              height: 22,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  metaLine.isNotEmpty ? metaLine : '热门放送番剧',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.74),
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w500,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            // Slot 4: Fixed-height synopsis box prevents vertical jumps.
                            SizedBox(
                              height: 66,
                              child: ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 560),
                                child: Text(
                                  summary,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.86),
                                    fontSize: 14,
                                    height: 1.54,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 22),
                            // Slot 5: Uniform CTA button bar.
                            SizedBox(
                              height: 44,
                              child: Row(
                                children: [
                                  FilledButton.icon(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: Colors.black,
                                      minimumSize: const Size(144, 44),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 24,
                                      ),
                                      shape: const StadiumBorder(),
                                    ),
                                    onPressed: () => widget.onOpen(item),
                                    icon: const Icon(
                                      Icons.play_arrow_rounded,
                                      size: 22,
                                    ),
                                    label: const Text(
                                      '立即观看',
                                      style: TextStyle(
                                        fontSize: 15,
                                        height: 1.0,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  AppleLiquidGlassPillButton(
                                    label: '查看详情',
                                    icon: Icons.info_outline_rounded,
                                    overMedia: true,
                                    height: 44,
                                    onTap: () => widget.onOpen(item),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (showSidePoster) ...[
                      const SizedBox(width: 44),
                      GestureDetector(
                        onTap: () => widget.onOpen(item),
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: AnimatedSwitcher(
                            duration: disableMotion
                                ? Duration.zero
                                : const Duration(milliseconds: 420),
                            child: SizedBox(
                              key: ValueKey('hero_poster_${item.id}'),
                              height: posterHeight,
                              child: AspectRatio(
                                aspectRatio: 0.67,
                                child: DecoratedBox(
                                  decoration: ShapeDecoration(
                                    shape: AppleSquircleBorder.circular(
                                      18,
                                      side: BorderSide(
                                        color: Colors.white
                                            .withValues(alpha: 0.24),
                                        width: 0.9,
                                      ),
                                    ),
                                    shadows: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.62),
                                        blurRadius: 38,
                                        offset: const Offset(0, 18),
                                      ),
                                    ],
                                  ),
                                  child: AppleSquircleClip(
                                    radius: 17,
                                    child: NetworkImgLayer(
                                      src: posterUrl,
                                      width: posterHeight * 0.67,
                                      height: posterHeight,
                                      borderRadius: BorderRadius.zero,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // Floating Liquid Glass carousel prev/next arrows on hover.
              if (_count > 1) ...[
                Positioned(
                  left: 18,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 160),
                      opacity: _hovered ? 1 : 0,
                      child: AppleLiquidGlassCircleButton(
                        tooltip: '上一部',
                        icon: Icons.chevron_left_rounded,
                        iconSize: 24,
                        size: 42,
                        overMedia: true,
                        onTap: () => _goTo(_index - 1),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 18,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 160),
                      opacity: _hovered ? 1 : 0,
                      child: AppleLiquidGlassCircleButton(
                        tooltip: '下一部',
                        icon: Icons.chevron_right_rounded,
                        iconSize: 24,
                        size: 42,
                        overMedia: true,
                        onTap: () => _goTo(_index + 1),
                      ),
                    ),
                  ),
                ),
                // Subtle indicator pills positioned cleanly above the shelf overlap.
                Positioned(
                  bottom: 52,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (int i = 0; i < _count; i++)
                        GestureDetector(
                          onTap: () => _goTo(i),
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: i == _index ? 26 : 8,
                              height: 6,
                              decoration: BoxDecoration(
                                color: i == _index
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.36),
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _fallbackBackdrop(String posterUrl, double width, double height) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 36, sigmaY: 36),
      child: Transform.scale(
        scale: 1.24,
        child: NetworkImgLayer(
          src: posterUrl,
          width: width,
          height: height,
          fit: BoxFit.cover,
          borderRadius: BorderRadius.zero,
        ),
      ),
    );
  }
}

class _HeroGlassPill extends StatelessWidget {
  const _HeroGlassPill({
    this.icon,
    this.iconColor,
    required this.text,
  });

  final IconData? icon;
  final Color? iconColor;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: 11),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.16),
          width: 0.65,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: iconColor ?? Colors.white),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              height: 1.0,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
