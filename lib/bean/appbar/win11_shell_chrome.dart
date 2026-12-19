import 'dart:io';

import 'package:flutter/material.dart';
import 'package:kazumi/services/platform/desktop_window_config.dart';
import 'package:kazumi/utils/win11_theme.dart';
import 'package:window_manager/window_manager.dart';

/// Marks widgets rendered inside the unified Windows 11 shell so child pages
/// suppress duplicate window caption buttons.
class Win11ShellScope extends InheritedWidget {
  const Win11ShellScope({
    super.key,
    required this.active,
    required super.child,
  });

  final bool active;

  static bool isInside(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<Win11ShellScope>()
            ?.active ??
        false;
  }

  @override
  bool updateShouldNotify(Win11ShellScope oldWidget) =>
      active != oldWidget.active;
}

/// Native-style Windows 11 Minimize / Maximize-Restore / Close caption buttons.
class Win11CaptionButtons extends StatefulWidget {
  const Win11CaptionButtons({super.key, this.height = 40});

  final double height;

  @override
  State<Win11CaptionButtons> createState() => _Win11CaptionButtonsState();
}

class _Win11CaptionButtonsState extends State<Win11CaptionButtons>
    with WindowListener {
  bool _isMaximized = false;

  @override
  void initState() {
    super.initState();
    if (Platform.isWindows) {
      windowManager.addListener(this);
      _syncMaximized();
    }
  }

  @override
  void dispose() {
    if (Platform.isWindows) {
      windowManager.removeListener(this);
    }
    super.dispose();
  }

  Future<void> _syncMaximized() async {
    try {
      final value = await windowManager.isMaximized();
      if (mounted && value != _isMaximized) {
        setState(() => _isMaximized = value);
      }
    } catch (_) {}
  }

  @override
  void onWindowMaximize() {
    if (mounted) setState(() => _isMaximized = true);
  }

  @override
  void onWindowUnmaximize() {
    if (mounted) setState(() => _isMaximized = false);
  }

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
    if (!Platform.isWindows || DesktopWindowConfig.showWindowButton) {
      return const SizedBox.shrink();
    }
    final isDark = Win11Colors.isDark(context);
    final iconColor =
        isDark ? Win11Colors.darkTextPrimary : Win11Colors.lightTextPrimary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _CaptionButton(
          height: widget.height,
          tooltip: '最小化',
          hoverColor: Win11Colors.subtleHover(context),
          pressedColor: Win11Colors.subtlePressed(context),
          iconColor: iconColor,
          hoverIconColor: iconColor,
          onTap: () => windowManager.minimize(),
          icon: _CaptionIconKind.minimize,
        ),
        _CaptionButton(
          height: widget.height,
          tooltip: _isMaximized ? '向下还原' : '最大化',
          hoverColor: Win11Colors.subtleHover(context),
          pressedColor: Win11Colors.subtlePressed(context),
          iconColor: iconColor,
          hoverIconColor: iconColor,
          onTap: _toggleMaximize,
          icon: _isMaximized
              ? _CaptionIconKind.restore
              : _CaptionIconKind.maximize,
        ),
        _CaptionButton(
          height: widget.height,
          tooltip: '关闭',
          hoverColor: Win11Colors.closeHoverBg,
          pressedColor: Win11Colors.closePressedBg,
          iconColor: iconColor,
          hoverIconColor: Colors.white,
          onTap: () => windowManager.close(),
          icon: _CaptionIconKind.close,
        ),
      ],
    );
  }
}

enum _CaptionIconKind { minimize, maximize, restore, close }

class _CaptionButton extends StatefulWidget {
  const _CaptionButton({
    required this.height,
    required this.tooltip,
    required this.hoverColor,
    required this.pressedColor,
    required this.iconColor,
    required this.hoverIconColor,
    required this.onTap,
    required this.icon,
  });

  final double height;
  final String tooltip;
  final Color hoverColor;
  final Color pressedColor;
  final Color iconColor;
  final Color hoverIconColor;
  final VoidCallback onTap;
  final _CaptionIconKind icon;

  @override
  State<_CaptionButton> createState() => _CaptionButtonState();
}

class _CaptionButtonState extends State<_CaptionButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final bg = _pressed
        ? widget.pressedColor
        : _hovered
            ? widget.hoverColor
            : Colors.transparent;
    final fg = _hovered || _pressed ? widget.hoverIconColor : widget.iconColor;

    return Tooltip(
      message: widget.tooltip,
      waitDuration: const Duration(milliseconds: 600),
      child: MouseRegion(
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
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            width: 46,
            height: widget.height,
            color: bg,
            alignment: Alignment.center,
            child: CustomPaint(
              size: const Size(10, 10),
              painter: _Win11CaptionIconPainter(
                kind: widget.icon,
                color: fg,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Win11CaptionIconPainter extends CustomPainter {
  const _Win11CaptionIconPainter({
    required this.kind,
    required this.color,
  });

  final _CaptionIconKind kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke
      ..isAntiAlias = false;

    switch (kind) {
      case _CaptionIconKind.minimize:
        canvas.drawLine(
          Offset(0, size.height / 2),
          Offset(size.width, size.height / 2),
          paint,
        );
      case _CaptionIconKind.maximize:
        canvas.drawRect(
          Rect.fromLTWH(0.5, 0.5, size.width - 1, size.height - 1),
          paint,
        );
      case _CaptionIconKind.restore:
        // Front square.
        canvas.drawRect(
          Rect.fromLTWH(0.5, 2.5, size.width - 3, size.height - 3),
          paint,
        );
        // Back square top-right L-shape.
        final path = Path()
          ..moveTo(2.5, 2.5)
          ..lineTo(2.5, 0.5)
          ..lineTo(size.width - 0.5, 0.5)
          ..lineTo(size.width - 0.5, size.height - 2.5)
          ..lineTo(size.width - 2.5, size.height - 2.5);
        canvas.drawPath(path, paint);
      case _CaptionIconKind.close:
        final xPaint = Paint()
          ..color = color
          ..strokeWidth = 1.15
          ..style = PaintingStyle.stroke
          ..isAntiAlias = true;
        canvas.drawLine(Offset.zero, Offset(size.width, size.height), xPaint);
        canvas.drawLine(Offset(size.width, 0), Offset(0, size.height), xPaint);
    }
  }

  @override
  bool shouldRepaint(_Win11CaptionIconPainter oldDelegate) =>
      kind != oldDelegate.kind || color != oldDelegate.color;
}

/// Unified Windows 11 desktop title bar with drag/double-click maximize,
/// integrated search trigger, and native-style caption buttons.
class Win11TitleBar extends StatelessWidget {
  const Win11TitleBar({
    super.key,
    required this.onSearchTap,
    this.title = 'Kazumi',
    this.height = 42,
  });

  final VoidCallback onSearchTap;
  final String title;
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
    final isDark = Win11Colors.isDark(context);
    final controlBg =
        isDark ? Win11Colors.darkControlBg : Colors.white.withValues(alpha: 0.78);
    final stroke = Win11Colors.stroke(context);

    return SizedBox(
      height: height,
      child: Row(
        children: [
          // Left drag region with app icon & title.
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onPanStart: (_) => windowManager.startDragging(),
              onDoubleTap: _toggleMaximize,
              child: Row(
                children: [
                  const SizedBox(width: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Image.asset(
                      'assets/images/logo/logo_rounded.png',
                      width: 18,
                      height: 18,
                      filterQuality: FilterQuality.medium,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    title,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const Spacer(),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 320),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Material(
                        color: controlBg,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                          side: BorderSide(color: stroke, width: 1),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(5),
                          onTap: onSearchTap,
                          child: SizedBox(
                            height: 28,
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.search_rounded,
                                    size: 14,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      '搜索番剧...',
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        fontSize: 12,
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ),
          Win11CaptionButtons(height: height),
        ],
      ),
    );
  }
}

/// Destination entry for the Windows 11 NavigationView left pane.
class Win11NavItem {
  const Win11NavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.onTap,
    this.selected = false,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final VoidCallback onTap;
  final bool selected;
}

/// Windows 11 NavigationView-style left pane with top-aligned destinations,
/// compact/expanded toggle, hairline divider, and signature 3px accent bar.
class Win11NavPane extends StatelessWidget {
  const Win11NavPane({
    super.key,
    required this.expanded,
    required this.onToggleExpanded,
    required this.primaryItems,
    required this.utilityItems,
    required this.footerItems,
  });

  final bool expanded;
  final VoidCallback onToggleExpanded;
  final List<Win11NavItem> primaryItems;
  final List<Win11NavItem> utilityItems;
  final List<Win11NavItem> footerItems;

  @override
  Widget build(BuildContext context) {
    final width = expanded ? 196.0 : 52.0;
    final stroke = Win11Colors.stroke(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      width: width,
      padding: const EdgeInsets.fromLTRB(4, 2, 4, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Hamburger toggle button.
          Align(
            alignment: Alignment.centerLeft,
            child: Tooltip(
              message: expanded ? '收起导航' : '展开导航',
              child: InkWell(
                borderRadius: BorderRadius.circular(5),
                onTap: onToggleExpanded,
                child: const SizedBox(
                  width: 44,
                  height: 36,
                  child: Icon(Icons.menu_rounded, size: 18),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          for (final item in primaryItems)
            _Win11NavTile(item: item, expanded: expanded),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Divider(height: 1, thickness: 1, color: stroke),
          ),
          for (final item in utilityItems)
            _Win11NavTile(item: item, expanded: expanded),
          const Spacer(),
          for (final item in footerItems)
            _Win11NavTile(item: item, expanded: expanded),
        ],
      ),
    );
  }
}

class _Win11NavTile extends StatefulWidget {
  const _Win11NavTile({
    required this.item,
    required this.expanded,
  });

  final Win11NavItem item;
  final bool expanded;

  @override
  State<_Win11NavTile> createState() => _Win11NavTileState();
}

class _Win11NavTileState extends State<_Win11NavTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final selected = widget.item.selected;
    final bg = selected
        ? Win11Colors.subtleHover(context)
        : _hovered
            ? Win11Colors.subtleHover(context)
            : Colors.transparent;
    final fg = selected ? colors.onSurface : colors.onSurfaceVariant;

    final tile = MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.item.onTap,
        child: Container(
          height: 38,
          margin: const EdgeInsets.symmetric(vertical: 1.5),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(5),
          ),
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              // Signature Windows 11 active accent indicator pill.
              AnimatedPositioned(
                duration: const Duration(milliseconds: 140),
                curve: Curves.easeOutCubic,
                left: 0,
                top: selected ? 10 : 19,
                bottom: selected ? 10 : 19,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 120),
                  opacity: selected ? 1 : 0,
                  child: Container(
                    width: 3,
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  SizedBox(
                    width: 44,
                    child: Icon(
                      selected ? widget.item.selectedIcon : widget.item.icon,
                      size: 18,
                      color: selected ? colors.onSurface : fg,
                    ),
                  ),
                  if (widget.expanded)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: Text(
                          widget.item.label,
                          maxLines: 1,
                          overflow: TextOverflow.clip,
                          softWrap: false,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 13.5,
                            fontWeight:
                                selected ? FontWeight.w600 : FontWeight.w400,
                            color: fg,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (widget.expanded) return tile;
    return Tooltip(
      message: widget.item.label,
      waitDuration: const Duration(milliseconds: 300),
      child: tile,
    );
  }
}
