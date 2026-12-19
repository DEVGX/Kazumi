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

/// Apple TV-inspired top floating bar with draggable window chrome,
/// centered frosted-glass capsule navigation, quick glass utility icons,
/// and subtle window caption controls on the far right.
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
    this.height = 64,
  });

  final List<AppleTvNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onSearch;
  final VoidCallback onHistory;
  final VoidCallback onDownloads;
  final VoidCallback onRules;
  final VoidCallback onSettings;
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
    final isDark = AppleTvColors.isDark(context);
    final compactWidth = MediaQuery.sizeOf(context).width < 980;

    return SizedBox(
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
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
            padding: const EdgeInsets.only(left: 22),
            child: Row(
              children: [
                // Brand mark.
                IgnorePointer(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppleSquircleClip(
                        radius: 6,
                        child: Image.asset(
                          'assets/images/logo/logo_rounded.png',
                          width: 22,
                          height: 22,
                          filterQuality: FilterQuality.medium,
                        ),
                      ),
                      if (!compactWidth) ...[
                        const SizedBox(width: 9),
                        Text(
                          'Kazumi',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                            color: AppleTvColors.textPrimary(context),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const Spacer(),
                // Quick glass icon actions.
                _GlassCircleIconButton(
                  tooltip: '搜索',
                  icon: Icons.search_rounded,
                  onTap: onSearch,
                ),
                const SizedBox(width: 6),
                _GlassCircleIconButton(
                  tooltip: '历史记录',
                  icon: Icons.history_rounded,
                  onTap: onHistory,
                ),
                if (!compactWidth) ...[
                  const SizedBox(width: 6),
                  _GlassCircleIconButton(
                    tooltip: '离线下载',
                    icon: Icons.download_outlined,
                    onTap: onDownloads,
                  ),
                  const SizedBox(width: 6),
                  _GlassCircleIconButton(
                    tooltip: '规则管理',
                    icon: Icons.extension_outlined,
                    onTap: onRules,
                  ),
                ],
                const SizedBox(width: 6),
                _GlassCircleIconButton(
                  tooltip: '设置',
                  icon: Icons.tune_rounded,
                  onTap: onSettings,
                ),
                const SizedBox(width: 8),
                Container(
                  width: 1,
                  height: 18,
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.14)
                      : Colors.black.withValues(alpha: 0.10),
                ),
                const SizedBox(width: 2),
                Align(
                  alignment: Alignment.topCenter,
                  child: Win11CaptionButtons(height: height),
                ),
              ],
            ),
          ),
          // Centered signature Apple TV floating glass capsule nav.
          _FloatingGlassPillNav(
            destinations: destinations,
            selectedIndex: selectedIndex,
            onSelect: onSelect,
            compact: compactWidth,
          ),
        ],
      ),
    );
  }
}

class _FloatingGlassPillNav extends StatelessWidget {
  const _FloatingGlassPillNav({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelect,
    required this.compact,
  });

  final List<AppleTvNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isDark = AppleTvColors.isDark(context);
    final highContrast = MediaQuery.highContrastOf(context);
    final fill = highContrast
        ? (isDark ? const Color(0xFF1C1C1E) : Colors.white)
        : (isDark
            ? const Color(0xFF1C1C1E).withValues(alpha: 0.68)
            : Colors.white.withValues(alpha: 0.72));
    final border = highContrast
        ? (isDark ? Colors.white.withValues(alpha: 0.36) : Colors.black.withValues(alpha: 0.28))
        : AppleTvColors.glassBorder(context);

    final pill = DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border, width: highContrast ? 1.2 : 0.8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.38 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int i = 0; i < destinations.length; i++)
              _PillNavItem(
                destination: destinations[i],
                selected: i == selectedIndex,
                compact: compact,
                onTap: () => onSelect(i),
              ),
          ],
        ),
      ),
    );

    if (highContrast) return pill;
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: pill,
      ),
    );
  }
}

class _PillNavItem extends StatefulWidget {
  const _PillNavItem({
    required this.destination,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  final AppleTvNavDestination destination;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  State<_PillNavItem> createState() => _PillNavItemState();
}

class _PillNavItemState extends State<_PillNavItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = AppleTvColors.isDark(context);
    final selected = widget.selected;

    final bg = selected
        ? (isDark ? Colors.white : const Color(0xFF1D1D1F))
        : _hovered
            ? AppleTvColors.subtleHover(context)
            : Colors.transparent;
    final fg = selected
        ? (isDark ? Colors.black : Colors.white)
        : AppleTvColors.textPrimary(context)
            .withValues(alpha: isDark ? 0.86 : 0.78);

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
            horizontal: widget.compact ? 10 : 16,
            vertical: 7,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(999),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color:
                          Colors.black.withValues(alpha: isDark ? 0.25 : 0.14),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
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
                  fontSize: 13,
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

class _GlassCircleIconButton extends StatefulWidget {
  const _GlassCircleIconButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  @override
  State<_GlassCircleIconButton> createState() => _GlassCircleIconButtonState();
}

class _GlassCircleIconButtonState extends State<_GlassCircleIconButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = AppleTvColors.isDark(context);
    final fill = _hovered
        ? (isDark
            ? Colors.white.withValues(alpha: 0.18)
            : Colors.black.withValues(alpha: 0.10))
        : (isDark
            ? Colors.white.withValues(alpha: 0.08)
            : Colors.black.withValues(alpha: 0.045));

    return Tooltip(
      message: widget.tooltip,
      waitDuration: const Duration(milliseconds: 350),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: fill,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppleTvColors.glassBorder(context),
                width: 0.8,
              ),
            ),
            alignment: Alignment.center,
            child: Icon(
              widget.icon,
              size: 16,
              color: AppleTvColors.textPrimary(context),
            ),
          ),
        ),
      ),
    );
  }
}

/// Cinematic Apple TV Spotlight Hero Banner adapted for portrait Bangumi
/// artwork by rendering a softly blurred ambient backdrop with a sharp
/// floating poster on the right and editorial metadata + pill CTA on the left.
class AppleTvSpotlightBanner extends StatefulWidget {
  const AppleTvSpotlightBanner({
    super.key,
    required this.items,
    required this.onOpen,
  });

  final List<BangumiItem> items;
  final ValueChanged<BangumiItem> onOpen;

  @override
  State<AppleTvSpotlightBanner> createState() => _AppleTvSpotlightBannerState();
}

class _AppleTvSpotlightBannerState extends State<AppleTvSpotlightBanner> {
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
  void didUpdateWidget(covariant AppleTvSpotlightBanner oldWidget) {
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
    final screenWidth = MediaQuery.sizeOf(context).width;
    final showPoster = screenWidth >= 760;
    final bannerHeight = screenWidth >= 1180 ? 410.0 : 340.0;
    final disableMotion = MediaQuery.disableAnimationsOf(context);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 8, 32, 28),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: const Color(0xFF141416),
            shape: AppleSquircleBorder.circular(
              24,
              side: BorderSide(
                color: Colors.white.withValues(alpha: 0.14),
                width: 0.9,
              ),
            ),
            shadows: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.48),
                blurRadius: 36,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: AppleSquircleClip(
            radius: 24,
            child: SizedBox(
              height: bannerHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Smoothly cross-faded blurred ambient backdrop.
                  AnimatedSwitcher(
                    duration: disableMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 520),
                child: SizedBox.expand(
                  key: ValueKey('bg_${item.id}'),
                  child: ImageFiltered(
                    imageFilter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
                    child: Transform.scale(
                      scale: 1.18,
                      child: NetworkImgLayer(
                        src: imageUrl,
                        width: 960,
                        height: bannerHeight,
                        fit: BoxFit.cover,
                        borderRadius: BorderRadius.zero,
                      ),
                    ),
                  ),
                ),
              ),
              // Cinema dark gradient scrim for crisp white typography.
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    stops: [0.0, 0.46, 1.0],
                    colors: [
                      Color(0xDC050507),
                      Color(0x9E0A0A0E),
                      Color(0x45000000),
                    ],
                  ),
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.0, 0.55, 1.0],
                    colors: [
                      Color(0x28000000),
                      Color(0x00000000),
                      Color(0xB8000000),
                    ],
                  ),
                ),
              ),
              // Foreground content.
              Padding(
                padding: EdgeInsets.fromLTRB(
                  showPoster ? 40 : 28,
                  28,
                  showPoster ? 40 : 28,
                  28,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Left editorial metadata & CTA.
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        switchInCurve: Curves.easeOutCubic,
                        child: Column(
                          key: ValueKey('meta_${item.id}'),
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                _SpotlightPill(
                                  text: '热门精选',
                                  background:
                                      Colors.white.withValues(alpha: 0.16),
                                  foreground: Colors.white,
                                ),
                                if (item.ratingScore > 0)
                                  _SpotlightPill(
                                    icon: Icons.star_rounded,
                                    text: item.ratingScore.toStringAsFixed(1),
                                    background: const Color(0xFFFFD60A)
                                        .withValues(alpha: 0.22),
                                    foreground: const Color(0xFFFFE066),
                                  ),
                                for (final tag in tags)
                                  _SpotlightPill(
                                    text: tag,
                                    background:
                                        Colors.white.withValues(alpha: 0.08),
                                    foreground:
                                        Colors.white.withValues(alpha: 0.85),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Text(
                              title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                height: 1.15,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.6,
                              ),
                            ),
                            if (subtitle.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.68),
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                            if (summary.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 560),
                                child: Text(
                                  summary,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.82),
                                    fontSize: 13.5,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 20),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: Colors.black,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 22,
                                      vertical: 12,
                                    ),
                                    shape: const StadiumBorder(),
                                  ),
                                  onPressed: () => widget.onOpen(item),
                                  icon: const Icon(Icons.play_arrow_rounded,
                                      size: 20),
                                  label: const Text(
                                    '立即观看',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                if (item.airDate.isNotEmpty)
                                  Text(
                                    item.airDate,
                                    style: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: 0.65),
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Right floating crisp portrait poster.
                    if (showPoster) ...[
                      const SizedBox(width: 32),
                      GestureDetector(
                        onTap: () => widget.onOpen(item),
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 380),
                            child: DecoratedBox(
                              key: ValueKey('poster_${item.id}'),
                              decoration: ShapeDecoration(
                                shape: AppleSquircleBorder.circular(
                                  16,
                                  side: BorderSide(
                                    color: Colors.white.withValues(alpha: 0.28),
                                    width: 1,
                                  ),
                                ),
                                shadows: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.58),
                                    blurRadius: 32,
                                    offset: const Offset(0, 16),
                                  ),
                                ],
                              ),
                              child: AspectRatio(
                                aspectRatio: 0.67,
                                child: AppleSquircleClip(
                                  radius: 15,
                                  child: NetworkImgLayer(
                                    src: imageUrl,
                                    width: bannerHeight * 0.67,
                                    height: bannerHeight,
                                    borderRadius: BorderRadius.zero,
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
              // Carousel prev / next arrows on hover.
              if (_count > 1) ...[
                Positioned(
                  left: 12,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 160),
                      opacity: _hovered ? 1 : 0,
                      child: _SpotlightArrowButton(
                        icon: Icons.chevron_left_rounded,
                        onTap: () => _goTo(_index - 1),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 12,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 160),
                      opacity: _hovered ? 1 : 0,
                      child: _SpotlightArrowButton(
                        icon: Icons.chevron_right_rounded,
                        onTap: () => _goTo(_index + 1),
                      ),
                    ),
                  ),
                ),
                // Bottom-center indicator pills.
                Positioned(
                  bottom: 14,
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
                              width: i == _index ? 22 : 7,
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
        ),
      ),
    );
  }
}

class _SpotlightPill extends StatelessWidget {
  const _SpotlightPill({
    this.icon,
    required this.text,
    required this.background,
    required this.foreground,
  });

  final IconData? icon;
  final String text;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.14),
          width: 0.7,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: foreground),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(
              color: foreground,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SpotlightArrowButton extends StatelessWidget {
  const _SpotlightArrowButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.48),
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.22),
              width: 0.8,
            ),
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 22, color: Colors.white),
        ),
      ),
    );
  }
}
