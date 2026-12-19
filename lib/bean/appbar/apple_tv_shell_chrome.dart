import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:kazumi/bean/appbar/win11_shell_chrome.dart';
import 'package:kazumi/bean/card/network_img_layer.dart';
import 'package:kazumi/modules/bangumi/bangumi_item.dart';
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
/// Falls back to a high-contrast opaque fill when High Contrast is enabled.
class AppleLiquidGlassSurface extends StatelessWidget {
  const AppleLiquidGlassSurface({
    super.key,
    required this.child,
    this.borderRadius,
    this.circular = false,
    this.blurSigma = 26,
    this.overMedia = false,
    this.padding = EdgeInsets.zero,
    this.shadowOpacity,
  });

  final Widget child;
  final double? borderRadius;
  final bool circular;
  final double blurSigma;
  final bool overMedia;
  final EdgeInsetsGeometry padding;
  final double? shadowOpacity;

  @override
  Widget build(BuildContext context) {
    final isDark = AppleTvColors.isDark(context);
    final highContrast = MediaQuery.highContrastOf(context);
    final useDarkGlass = overMedia || isDark;
    final radius = borderRadius ?? 999.0;

    final ShapeBorder shape = circular
        ? CircleBorder(
            side: BorderSide(
              color: Colors.white.withValues(
                alpha: highContrast
                    ? 0.45
                    : (useDarkGlass ? 0.24 : 0.85),
              ),
              width: highContrast ? 1.3 : 1.0,
            ),
          )
        : (radius >= 900
            ? StadiumBorder(
                side: BorderSide(
                  color: Colors.white.withValues(
                    alpha: highContrast
                        ? 0.45
                        : (useDarkGlass ? 0.24 : 0.85),
                  ),
                  width: highContrast ? 1.3 : 1.0,
                ),
              )
            : AppleSquircleBorder.circular(
                radius,
                side: BorderSide(
                  color: Colors.white.withValues(
                    alpha: highContrast
                        ? 0.45
                        : (useDarkGlass ? 0.22 : 0.80),
                  ),
                  width: highContrast ? 1.3 : 1.0,
                ),
              ));

    final gradient = highContrast
        ? null
        : LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: useDarkGlass
                ? [
                    Colors.white.withValues(alpha: overMedia ? 0.20 : 0.16),
                    const Color(0xFF1A1A1E)
                        .withValues(alpha: overMedia ? 0.56 : 0.66),
                  ]
                : [
                    Colors.white.withValues(alpha: 0.86),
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
              alpha: shadowOpacity ?? (useDarkGlass ? 0.44 : 0.11),
            ),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Top specular rim highlight characteristic of Liquid Glass.
          if (!highContrast)
            Positioned(
              left: circular ? 6 : 12,
              right: circular ? 6 : 12,
              top: 0.8,
              child: IgnorePointer(
                child: Container(
                  height: 1.0,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.0),
                        Colors.white.withValues(
                          alpha: useDarkGlass ? 0.42 : 0.92,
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
        ? 0.92
        : (_hovered && !disableMotion ? 1.06 : 1.0);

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
              width: 36,
              height: 36,
              child: AppleLiquidGlassSurface(
                circular: true,
                blurSigma: 24,
                overMedia: widget.overMedia,
                shadowOpacity: _hovered ? 0.48 : 0.24,
                child: Center(
                  child: Icon(
                    Icons.chevron_left_rounded,
                    size: 23,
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

/// Floating circular Liquid Glass icon button for toolbars and overlays.
class AppleLiquidGlassCircleButton extends StatefulWidget {
  const AppleLiquidGlassCircleButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onTap,
    this.size = 36,
    this.iconSize = 17,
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
            scale: _hovered && enabled && !disableMotion ? 1.07 : 1.0,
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
                  shadowOpacity: _hovered ? 0.44 : 0.22,
                  child: Center(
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
      ),
    );
  }
}

/// Floating Liquid Glass capsule button with icon/label for toolbar actions.
class AppleLiquidGlassPillButton extends StatefulWidget {
  const AppleLiquidGlassPillButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.overMedia = false,
    this.height = 36,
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
                shadowOpacity: _hovered ? 0.44 : 0.22,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(widget.icon, size: 15, color: fg),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      widget.label,
                      style: TextStyle(
                        fontSize: 13,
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
    this.height = 68,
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
    final compactWidth = MediaQuery.sizeOf(context).width < 980;
    final fg = isDark ? Colors.white : AppleTvColors.textPrimary(context);

    return SizedBox(
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Soft scroll edge gradient fade so floating Liquid Glass always reads clearly.
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: isDark
                        ? [
                            Colors.black.withValues(alpha: overMedia ? 0.54 : 0.72),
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
          // Full-bar drag & double-click maximize region.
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
                  size: 36,
                  onTap: onSearch,
                ),
                const SizedBox(width: 8),
                AppleLiquidGlassCircleButton(
                  tooltip: '历史记录',
                  icon: Icons.history_rounded,
                  overMedia: overMedia,
                  size: 36,
                  onTap: onHistory,
                ),
                if (!compactWidth) ...[
                  const SizedBox(width: 8),
                  AppleLiquidGlassCircleButton(
                    tooltip: '离线下载',
                    icon: Icons.download_outlined,
                    overMedia: overMedia,
                    size: 36,
                    onTap: onDownloads,
                  ),
                  const SizedBox(width: 8),
                  AppleLiquidGlassCircleButton(
                    tooltip: '规则管理',
                    icon: Icons.extension_outlined,
                    overMedia: overMedia,
                    size: 36,
                    onTap: onRules,
                  ),
                ],
                const SizedBox(width: 8),
                AppleLiquidGlassCircleButton(
                  tooltip: '设置',
                  icon: Icons.tune_rounded,
                  overMedia: overMedia,
                  size: 36,
                  onTap: onSettings,
                ),
                const SizedBox(width: 10),
                Container(
                  width: 1,
                  height: 18,
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.22)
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
          // Centered signature Apple TV floating Liquid Glass capsule nav.
          AppleLiquidGlassSurface(
            borderRadius: 999,
            blurSigma: 28,
            overMedia: overMedia,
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
        : (useDark ? Colors.white.withValues(alpha: 0.90) : const Color(0xFF1D1D1F));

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
            horizontal: widget.compact ? 11 : 17,
            vertical: 7,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(999),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color:
                          Colors.black.withValues(alpha: useDark ? 0.30 : 0.16),
                      blurRadius: 12,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                selected
                    ? widget.destination.selectedIcon
                    : widget.destination.icon,
                size: 15,
                color: fg,
              ),
              const SizedBox(width: 6),
              Text(
                widget.destination.label,
                style: TextStyle(
                  fontSize: 13.5,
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

/// Full-bleed edge-to-edge tvOS Watch Now Hero Banner that extends right up
/// behind the floating Liquid Glass navigation bar and fades seamlessly into
/// the canvas below.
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

  int get _count => widget.items.length.clamp(0, 5);

  @override
  void initState() {
    super.initState();
    _startAutoAdvance();
  }

  @override
  void didUpdateWidget(covariant AppleTvFullBleedHero oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_count > 0 && _index >= _count) {
      _index = 0;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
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
    final imageUrl = item.images['large'] ?? '';
    final title = item.nameCn.trim().isNotEmpty ? item.nameCn : item.name;
    final subtitle = item.name.trim() != title.trim() ? item.name.trim() : '';
    final summary = item.summary.trim().replaceAll(RegExp(r'\s+'), ' ');
    final tags = item.tags.take(3).map((t) => t.name).toList();
    final size = MediaQuery.sizeOf(context);
    final canvas = AppleTvColors.canvas(context);
    final showPoster = size.width >= 820;
    final heroHeight = (size.height * 0.68).clamp(470.0, 620.0);
    final posterHeight = (heroHeight - 170.0).clamp(260.0, 380.0);
    final disableMotion = MediaQuery.disableAnimationsOf(context);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: SizedBox(
        width: double.infinity,
        height: heroHeight,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Full-bleed blurred ambient backdrop extending under top nav bar.
            AnimatedSwitcher(
              duration: disableMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 560),
              child: SizedBox.expand(
                key: ValueKey('hero_bg_${item.id}'),
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(sigmaX: 36, sigmaY: 36),
                  child: Transform.scale(
                    scale: 1.24,
                    child: NetworkImgLayer(
                      src: imageUrl,
                      width: size.width,
                      height: heroHeight,
                      fit: BoxFit.cover,
                      borderRadius: BorderRadius.zero,
                    ),
                  ),
                ),
              ),
            ),
            // Left-to-right cinema scrim for razor-sharp white typography.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  stops: [0.0, 0.42, 0.78, 1.0],
                  colors: [
                    Color(0xD8000000),
                    Color(0xA4060608),
                    Color(0x48000000),
                    Color(0x28000000),
                  ],
                ),
              ),
            ),
            // Seamless bottom fade straight into the app canvas.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.25, 0.68, 0.90, 1.0],
                  colors: [
                    const Color(0x66000000),
                    const Color(0x00000000),
                    const Color(0x20000000),
                    canvas.withValues(alpha: 0.76),
                    canvas,
                  ],
                ),
              ),
            ),
            // Hero editorial foreground.
            Padding(
              padding: EdgeInsets.fromLTRB(
                size.width >= 1100 ? 52 : 36,
                96,
                size.width >= 1100 ? 52 : 36,
                52,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: disableMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 320),
                      switchInCurve: Curves.easeOutCubic,
                      child: Column(
                        key: ValueKey('hero_meta_${item.id}'),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              const _HeroGlassPill(text: '今日推荐'),
                              if (item.ratingScore > 0)
                                _HeroGlassPill(
                                  icon: Icons.star_rounded,
                                  iconColor: const Color(0xFFFFD60A),
                                  text: item.ratingScore.toStringAsFixed(1),
                                ),
                              for (final tag in tags) _HeroGlassPill(text: tag),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: size.width >= 1180 ? 44 : 34,
                              height: 1.08,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1.0,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withValues(alpha: 0.48),
                                  blurRadius: 18,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                          ),
                          if (subtitle.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.72),
                                fontSize: 14.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                          if (summary.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 560),
                              child: Text(
                                summary,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.86),
                                  fontSize: 14.5,
                                  height: 1.52,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),
                          Wrap(
                            spacing: 12,
                            runSpacing: 10,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: Colors.black,
                                  minimumSize: const Size(140, 44),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 26,
                                    vertical: 12,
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
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              AppleLiquidGlassPillButton(
                                label: '查看详情',
                                icon: Icons.info_outline_rounded,
                                overMedia: true,
                                height: 44,
                                onTap: () => widget.onOpen(item),
                              ),
                              if (item.airDate.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(left: 4),
                                  child: Text(
                                    item.airDate,
                                    style: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: 0.68),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (showPoster) ...[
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
                                      color:
                                          Colors.white.withValues(alpha: 0.32),
                                      width: 1.1,
                                    ),
                                  ),
                                  shadows: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.66),
                                      blurRadius: 42,
                                      offset: const Offset(0, 20),
                                    ),
                                  ],
                                ),
                                child: AppleSquircleClip(
                                  radius: 17,
                                  child: NetworkImgLayer(
                                    src: imageUrl,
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
                left: 16,
                top: 0,
                bottom: 0,
                child: Center(
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 160),
                    opacity: _hovered ? 1 : 0,
                    child: AppleLiquidGlassCircleButton(
                      tooltip: '上一部',
                      icon: Icons.chevron_left_rounded,
                      iconSize: 22,
                      size: 40,
                      overMedia: true,
                      onTap: () => _goTo(_index - 1),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 16,
                top: 0,
                bottom: 0,
                child: Center(
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 160),
                    opacity: _hovered ? 1 : 0,
                    child: AppleLiquidGlassCircleButton(
                      tooltip: '下一部',
                      icon: Icons.chevron_right_rounded,
                      iconSize: 22,
                      size: 40,
                      overMedia: true,
                      onTap: () => _goTo(_index + 1),
                    ),
                  ),
                ),
              ),
              // Subtle indicator pills positioned cleanly at the bottom edge.
              Positioned(
                bottom: 18,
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
                                  : Colors.white.withValues(alpha: 0.34),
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
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.36),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.24),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: iconColor ?? Colors.white),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
