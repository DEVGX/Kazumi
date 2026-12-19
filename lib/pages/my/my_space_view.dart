import 'dart:io';
import 'package:flutter/material.dart';
import 'package:kazumi/bean/settings/settings_list.dart';
import 'package:kazumi/bean/widget/content_section.dart';
import 'package:kazumi/bean/widget/state_presentation.dart';
import 'package:kazumi/modules/my/watch_stats.dart';
import 'package:kazumi/utils/apple_squircle.dart';
import 'package:kazumi/utils/win11_theme.dart';
import 'package:material_new_shapes/material_new_shapes.dart';

enum MyDestination {
  theme,
  player,
  danmaku,
  rules,
  history,
  downloads,
  sync,
  storage,
  about,
}

const _tileRadius = BorderRadius.all(Radius.circular(28));

class MySpaceView extends StatelessWidget {
  const MySpaceView({
    super.key,
    required this.stats,
    required this.onOpen,
  });

  final WatchStats stats;
  final ValueChanged<MyDestination> onOpen;

  @override
  Widget build(BuildContext context) {
    if (Platform.isWindows) {
      return _AppleMySpaceView(stats: stats, onOpen: onOpen);
    }
    return LayoutBuilder(builder: (context, constraints) {
      final inset = constraints.maxWidth < 600 ? 16.0 : 32.0;
      final width = constraints.maxWidth - inset * 2;
      final largeText = MediaQuery.textScalerOf(context).scale(16) > 24;
      final wide = width >= 840 && !largeText;
      return SingleChildScrollView(
        key: const PageStorageKey('my-space'),
        padding: EdgeInsets.fromLTRB(inset, 12, inset, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: wide
                ? _WideSpaceLayout(stats: stats, onOpen: onOpen)
                : _CompactSpaceLayout(
                    stats: stats,
                    onOpen: onOpen,
                    stackTools: width < 280 || largeText,
                  ),
          ),
        ),
      );
    });
  }
}

class _WideSpaceLayout extends StatelessWidget {
  const _WideSpaceLayout({required this.stats, required this.onOpen});

  final WatchStats stats;
  final ValueChanged<MyDestination> onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _AdaptivePair(
          gap: 20,
          first: const _SpaceHeading(),
          second: _WatchStatsPanel(
            bangumiCount: stats.watchedBangumiCount,
            episodeCount: stats.watchedEpisodeCount,
          ),
        ),
        const SizedBox(height: 28),
        _AdaptivePair(
          first: _RulesTile(onTap: () => onOpen(MyDestination.rules)),
          second: _AdaptivePair(
            first: _ToolTile(
              icon: Icons.history_rounded,
              title: '历史记录',
              caption: stats.watchedBangumiCount == 0 ? '暂无观看记录' : '查看观看记录',
              color: colors.secondaryContainer,
              foreground: colors.onSecondaryContainer,
              onTap: () => onOpen(MyDestination.history),
            ),
            second: _ToolTile(
              icon: Icons.download_rounded,
              title: '离线下载',
              caption: stats.downloadTaskCount == 0
                  ? '管理离线内容'
                  : '${stats.downloadTaskCount} 集下载任务',
              color: colors.tertiaryContainer,
              foreground: colors.onTertiaryContainer,
              onTap: () => onOpen(MyDestination.downloads),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _AdaptivePair(
          first: _PreferencesPanel(onOpen: onOpen),
          second: _AdaptivePair(
            first: _ToolTile(
              icon: Icons.cloud_sync_rounded,
              title: '同步备份',
              caption: '跨设备同步数据',
              color: colors.surfaceContainer,
              foreground: colors.onSurface,
              onTap: () => onOpen(MyDestination.sync),
            ),
            second: _ToolTile(
              icon: Icons.cleaning_services_rounded,
              title: '存储管理',
              caption: '缓存与日志',
              color: colors.surfaceContainer,
              foreground: colors.onSurface,
              onTap: () => onOpen(MyDestination.storage),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Align(
          alignment: Alignment.center,
          child: _ExpressiveAction(
            color: colors.surfaceContainerLow,
            foreground: colors.onSurfaceVariant,
            onTap: () => onOpen(MyDestination.about),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.info_outline_rounded, size: 20),
                  SizedBox(width: 8),
                  Flexible(child: Text('关于 Kazumi')),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CompactSpaceLayout extends StatelessWidget {
  const _CompactSpaceLayout({
    required this.stats,
    required this.onOpen,
    required this.stackTools,
  });

  final WatchStats stats;
  final ValueChanged<MyDestination> onOpen;
  final bool stackTools;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _WatchStatsPanel(
          bangumiCount: stats.watchedBangumiCount,
          episodeCount: stats.watchedEpisodeCount,
          compact: true,
        ),
        const SizedBox(height: 12),
        _AdaptivePair(
          stack: stackTools,
          first: _ToolTile(
            icon: Icons.history_rounded,
            title: '历史记录',
            caption: stats.watchedBangumiCount == 0 ? '暂无观看记录' : '查看观看记录',
            color: colors.secondaryContainer,
            foreground: colors.onSecondaryContainer,
            compact: true,
            onTap: () => onOpen(MyDestination.history),
          ),
          second: _ToolTile(
            icon: Icons.download_rounded,
            title: '离线下载',
            caption: stats.downloadTaskCount == 0
                ? '管理离线内容'
                : '${stats.downloadTaskCount} 集下载任务',
            color: colors.secondaryContainer,
            foreground: colors.onSecondaryContainer,
            compact: true,
            onTap: () => onOpen(MyDestination.downloads),
          ),
        ),
        const SizedBox(height: 24),
        ContentSection.group(
          title: '内容与偏好',
          children: [
            _entry('规则设置', Icons.extension_rounded, MyDestination.rules),
            _entry('外观设置', Icons.palette_rounded, MyDestination.theme),
            _entry('播放设置', Icons.play_circle_rounded, MyDestination.player),
            _entry('弹幕设置', Icons.subtitles_rounded, MyDestination.danmaku),
          ],
        ),
        const SizedBox(height: 24),
        ContentSection.group(
          title: '数据与应用',
          children: [
            _entry('同步备份', Icons.cloud_sync_rounded, MyDestination.sync),
            _entry(
                '存储管理', Icons.cleaning_services_rounded, MyDestination.storage),
            _entry(
                '关于 Kazumi', Icons.info_outline_rounded, MyDestination.about),
          ],
        ),
      ],
    );
  }

  Widget _entry(String title, IconData icon, MyDestination destination) =>
      SettingsTile(
        title: Text(title),
        leading: icon,
        trailing: const Icon(Icons.chevron_right_rounded, size: 20),
        onPressed: (_) => onOpen(destination),
      );
}

class _WatchStatsPanel extends StatelessWidget {
  const _WatchStatsPanel({
    required this.bangumiCount,
    required this.episodeCount,
    this.compact = false,
  });

  final int bangumiCount;
  final int episodeCount;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isWin11 = Platform.isWindows;
    return Material(
      color: compact ? colors.primaryContainer : colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius:
            BorderRadius.circular(isWin11 ? 8 : (compact ? 28 : 48)),
        side: isWin11
            ? BorderSide(color: Win11Colors.stroke(context), width: 1)
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (compact)
              Row(
                children: [
                  StateIconBadge(
                    shape: MaterialShapes.sunny,
                    icon: Icons.sentiment_satisfied_alt_rounded,
                    size: 32,
                    iconSize: 14,
                    backgroundColor: colors.primary,
                    foregroundColor: colors.onPrimary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text('观看足迹',
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(
                                  color: colors.onPrimaryContainer,
                                  fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              )
            else
              Text('观看统计',
                  style: Theme.of(context)
                      .textTheme
                      .labelMedium
                      ?.copyWith(color: colors.onSurfaceVariant)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _StatCount(
                    value: bangumiCount,
                    label: '看过番剧',
                    foreground: compact ? colors.onPrimaryContainer : null,
                  ),
                ),
                if (compact)
                  SizedBox(
                    height: 32,
                    child: VerticalDivider(
                      width: 24,
                      color: colors.onPrimaryContainer.withValues(alpha: .16),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Icon(Icons.auto_awesome_rounded,
                        color: colors.primary, size: 20),
                  ),
                Expanded(
                  child: _StatCount(
                    value: episodeCount,
                    label: '观看集数',
                    foreground: compact ? colors.onPrimaryContainer : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCount extends StatelessWidget {
  const _StatCount({required this.value, required this.label, this.foreground});

  final int value;
  final String label;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        // Scale large totals without shrinking their labels.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text('$value',
              style: theme.textTheme.displaySmall?.copyWith(
                  color: foreground ?? theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()])),
        ),
        const SizedBox(height: 2),
        Text(label,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelMedium?.copyWith(
                color: foreground ?? theme.colorScheme.onSurfaceVariant)),
      ],
    );
  }
}

class _SpaceHeading extends StatelessWidget {
  const _SpaceHeading();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: Text(
            '个人中心',
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.onSurface,
                  height: 1.2,
                ),
          ),
        ),
        const SizedBox(width: 12),
        StateIconBadge(
          shape: MaterialShapes.sunny,
          icon: Icons.sentiment_satisfied_alt_rounded,
          size: 64,
          iconSize: 28,
          backgroundColor: colors.tertiaryContainer,
          foregroundColor: colors.onTertiaryContainer,
        ),
      ],
    );
  }
}

class _RulesTile extends StatelessWidget {
  const _RulesTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return _ExpressiveAction(
      color: colors.primary,
      foreground: colors.onPrimary,
      radius: Platform.isWindows
          ? const BorderRadius.all(Radius.circular(8))
          : const BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(64),
              bottomLeft: Radius.circular(28),
              bottomRight: Radius.circular(28),
            ),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('规则设置',
                      style: text.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colors.onPrimary)),
                  const SizedBox(height: 6),
                  Text('管理番剧来源',
                      style:
                          text.bodyMedium?.copyWith(color: colors.onPrimary)),
                  const SizedBox(height: 20),
                  _ArrowCue(
                      color: colors.onPrimary, foreground: colors.primary),
                ],
              ),
            ),
            const SizedBox(width: 12),
            StateIconBadge(
              shape: MaterialShapes.clover4Leaf,
              icon: Icons.extension_rounded,
              size: 80,
              iconSize: 36,
              backgroundColor: colors.primaryContainer,
              foregroundColor: colors.onPrimaryContainer,
            ),
          ],
        ),
      ),
    );
  }
}

class _ToolTile extends StatelessWidget {
  const _ToolTile({
    required this.icon,
    required this.title,
    required this.caption,
    required this.color,
    required this.foreground,
    required this.onTap,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String caption;
  final Color color;
  final Color foreground;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return _ExpressiveAction(
      color: color,
      foreground: foreground,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.all(compact ? 16 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(icon, size: compact ? 24 : 30),
                const Spacer(),
                const Icon(Icons.arrow_forward_rounded, size: 20),
              ],
            ),
            SizedBox(height: compact ? 12 : 26),
            Text(title,
                style: text.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700, color: foreground)),
            SizedBox(height: compact ? 4 : 6),
            Text(caption,
                style:
                    text.bodySmall?.copyWith(color: foreground, height: 1.4)),
          ],
        ),
      ),
    );
  }
}

class _PreferencesPanel extends StatelessWidget {
  const _PreferencesPanel({required this.onOpen});

  final ValueChanged<MyDestination> onOpen;

  static const _entries = [
    ('外观', Icons.palette_rounded, MyDestination.theme),
    ('播放', Icons.play_circle_rounded, MyDestination.player),
    ('弹幕', Icons.subtitles_rounded, MyDestination.danmaku),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isWin11 = Platform.isWindows;
    return Material(
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius:
            isWin11 ? const BorderRadius.all(Radius.circular(8)) : _tileRadius,
        side: isWin11
            ? BorderSide(color: Win11Colors.stroke(context), width: 1)
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text('偏好设置',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700, color: colors.onSurface)),
            ),
            const SizedBox(height: 16),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < _entries.length; i++) ...[
                    if (i > 0) const SizedBox(width: 4),
                    Expanded(child: _button(i)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _button(int index) {
    final (label, icon, destination) = _entries[index];
    return _PreferenceAction(
      icon: icon,
      label: label,
      first: index == 0,
      last: index == _entries.length - 1,
      onTap: () => onOpen(destination),
    );
  }
}

class _PreferenceAction extends StatelessWidget {
  const _PreferenceAction({
    required this.icon,
    required this.label,
    required this.first,
    required this.last,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool first;
  final bool last;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return _ExpressiveAction(
      color: colors.secondaryContainer,
      foreground: colors.onSecondaryContainer,
      radius: Platform.isWindows
          ? const BorderRadius.all(Radius.circular(6))
          : BorderRadius.horizontal(
              left: Radius.circular(first ? 24 : 8),
              right: Radius.circular(last ? 24 : 8),
            ),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 28),
            const SizedBox(height: 10),
            Text(label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.onSecondaryContainer)),
          ],
        ),
      ),
    );
  }
}

class MySettingsButton extends StatelessWidget {
  const MySettingsButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (Platform.isWindows) {
      return Tooltip(
        message: '全部设置',
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: ShapeDecoration(
                color: AppleTvColors.controlFill(context),
                shape: AppleSquircleBorder.circular(
                  999,
                  side: BorderSide(
                    color: AppleTvColors.glassBorder(context),
                    width: 0.7,
                  ),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.tune_rounded,
                    size: 15,
                    color: AppleTvColors.textPrimary(context),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '全部设置',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppleTvColors.textPrimary(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    final colors = Theme.of(context).colorScheme;
    return Tooltip(
      message: '全部设置',
      child: FilledButton.tonalIcon(
        style: StateActionButton.styleOf(context).copyWith(
          backgroundColor: WidgetStatePropertyAll(colors.surfaceContainerHigh),
          foregroundColor: WidgetStatePropertyAll(colors.onSurface),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          ),
        ),
        onPressed: onTap,
        icon: const Icon(Icons.tune_rounded, size: 20),
        label: const Text('设置'),
      ),
    );
  }
}

class _ArrowCue extends StatelessWidget {
  const _ArrowCue({required this.color, required this.foreground});

  final Color color;
  final Color foreground;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Container(
          width: 52,
          height: 32,
          decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(Platform.isWindows ? 6 : 20)),
          child: Icon(Icons.arrow_forward_rounded, color: foreground, size: 20),
        ),
      );
}

class _ExpressiveAction extends StatefulWidget {
  const _ExpressiveAction({
    required this.color,
    required this.foreground,
    required this.onTap,
    required this.child,
    this.radius = _tileRadius,
  });

  final Color color;
  final Color foreground;
  final VoidCallback onTap;
  final Widget child;
  final BorderRadius radius;

  @override
  State<_ExpressiveAction> createState() => _ExpressiveActionState();
}

class _ExpressiveActionState extends State<_ExpressiveAction> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isWin11 = Platform.isWindows;
    final effectiveRadius =
        isWin11 ? const BorderRadius.all(Radius.circular(8)) : widget.radius;
    final reducedMotion = MediaQuery.disableAnimationsOf(context) || isWin11;
    final duration = reducedMotion
        ? Duration.zero
        : Duration(milliseconds: _pressed ? 150 : 300);
    return Semantics(
      button: true,
      child: AnimatedScale(
        scale: _pressed && !reducedMotion ? .97 : 1,
        duration: duration,
        curve: _pressed ? Curves.easeOutCubic : Curves.easeOutBack,
        child: AnimatedContainer(
          duration: duration,
          curve: Curves.easeOutCubic,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: isWin11
                ? effectiveRadius
                : (_pressed ? BorderRadius.circular(16) : effectiveRadius),
            border: isWin11 &&
                    widget.color != Theme.of(context).colorScheme.primary
                ? Border.all(color: Win11Colors.stroke(context), width: 1)
                : null,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: widget.onTap,
              onHighlightChanged: (value) => setState(() => _pressed = value),
              overlayColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.pressed)) {
                  return widget.foreground.withValues(alpha: .10);
                }
                if (states.contains(WidgetState.focused)) {
                  return widget.foreground.withValues(alpha: .12);
                }
                if (states.contains(WidgetState.hovered)) {
                  return widget.foreground.withValues(alpha: .08);
                }
                return null;
              }),
              child: IconTheme.merge(
                data: IconThemeData(color: widget.foreground),
                child: DefaultTextStyle.merge(
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: widget.foreground,
                      ),
                  child: widget.child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AdaptivePair extends StatelessWidget {
  const _AdaptivePair({
    required this.first,
    required this.second,
    this.stack = false,
    this.gap = 12,
  });

  final Widget first;
  final Widget second;
  final bool stack;
  final double gap;

  @override
  Widget build(BuildContext context) {
    if (stack) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [first, SizedBox(height: gap), second],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: first),
          SizedBox(width: gap),
          Expanded(child: second),
        ],
      ),
    );
  }
}

/// Authentic Apple System Settings / tvOS Profile layout for Windows desktop.
/// Zero Material You shapes, pastel bento blocks, or expressive spring blobs.
class _AppleMySpaceView extends StatelessWidget {
  const _AppleMySpaceView({
    required this.stats,
    required this.onOpen,
  });

  final WatchStats stats;
  final ValueChanged<MyDestination> onOpen;

  @override
  Widget build(BuildContext context) {
    final textPrimary = AppleTvColors.textPrimary(context);
    final textSecondary = AppleTvColors.textSecondary(context);

    return SingleChildScrollView(
      key: const PageStorageKey('apple-my-space'),
      padding: const EdgeInsets.fromLTRB(32, 16, 32, 48),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _AppleProfileHeader(
                onOpenAbout: () => onOpen(MyDestination.about),
              ),
              const SizedBox(height: 18),
              _AppleStatsStrip(
                bangumiCount: stats.watchedBangumiCount,
                episodeCount: stats.watchedEpisodeCount,
                downloadCount: stats.downloadTaskCount,
              ),
              const SizedBox(height: 28),
              _AppleSettingsSectionHeader(
                title: '常用',
                color: textSecondary,
              ),
              const SizedBox(height: 8),
              _AppleGroupedCard(
                rows: [
                  _AppleSettingsRow(
                    icon: Icons.history_rounded,
                    badgeColor: const Color(0xFF0A84FF),
                    title: '历史记录',
                    subtitle: stats.watchedBangumiCount == 0
                        ? '暂无观看记录'
                        : '已观看 ${stats.watchedBangumiCount} 部番剧',
                    onTap: () => onOpen(MyDestination.history),
                  ),
                  _AppleSettingsRow(
                    icon: Icons.download_rounded,
                    badgeColor: const Color(0xFF30D158),
                    title: '离线下载',
                    subtitle: stats.downloadTaskCount == 0
                        ? '管理本地离线剧集'
                        : '${stats.downloadTaskCount} 集下载任务',
                    onTap: () => onOpen(MyDestination.downloads),
                  ),
                  _AppleSettingsRow(
                    icon: Icons.extension_rounded,
                    badgeColor: const Color(0xFFFF9F0A),
                    title: '规则管理',
                    subtitle: '导入与配置番剧解析来源',
                    onTap: () => onOpen(MyDestination.rules),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              _AppleSettingsSectionHeader(
                title: '偏好',
                color: textSecondary,
              ),
              const SizedBox(height: 8),
              _AppleGroupedCard(
                rows: [
                  _AppleSettingsRow(
                    icon: Icons.palette_rounded,
                    badgeColor: const Color(0xFFBF5AF2),
                    title: '外观设置',
                    subtitle: '深浅色模式、强调色与字体',
                    onTap: () => onOpen(MyDestination.theme),
                  ),
                  _AppleSettingsRow(
                    icon: Icons.play_circle_filled_rounded,
                    badgeColor: const Color(0xFFFF375F),
                    title: '播放设置',
                    subtitle: '解码器、渲染与倍速偏好',
                    onTap: () => onOpen(MyDestination.player),
                  ),
                  _AppleSettingsRow(
                    icon: Icons.subtitles_rounded,
                    badgeColor: const Color(0xFF64D2FF),
                    title: '弹幕设置',
                    subtitle: '来源、屏蔽词与显示样式',
                    onTap: () => onOpen(MyDestination.danmaku),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              _AppleSettingsSectionHeader(
                title: '数据与应用',
                color: textSecondary,
              ),
              const SizedBox(height: 8),
              _AppleGroupedCard(
                rows: [
                  _AppleSettingsRow(
                    icon: Icons.cloud_rounded,
                    badgeColor: const Color(0xFF5E5CE6),
                    title: '同步备份',
                    subtitle: 'WebDAV 与 Bangumi 账号同步',
                    onTap: () => onOpen(MyDestination.sync),
                  ),
                  _AppleSettingsRow(
                    icon: Icons.storage_rounded,
                    badgeColor: const Color(0xFF8E8E93),
                    title: '存储管理',
                    subtitle: '图片缓存、下载目录与日志',
                    onTap: () => onOpen(MyDestination.storage),
                  ),
                  _AppleSettingsRow(
                    icon: Icons.info_rounded,
                    badgeColor: const Color(0xFF636366),
                    title: '关于 Kazumi',
                    subtitle: '版本信息与开源许可',
                    onTap: () => onOpen(MyDestination.about),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Center(
                child: Text(
                  'Kazumi · Apple TV Style',
                  style: TextStyle(
                    fontSize: 12,
                    color: textPrimary.withValues(alpha: 0.36),
                    letterSpacing: 0.1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppleProfileHeader extends StatelessWidget {
  const _AppleProfileHeader({required this.onOpenAbout});

  final VoidCallback onOpenAbout;

  @override
  Widget build(BuildContext context) {
    final textPrimary = AppleTvColors.textPrimary(context);
    final textSecondary = AppleTvColors.textSecondary(context);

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
      child: Material(
        type: MaterialType.transparency,
        shape: AppleSquircleBorder.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onOpenAbout,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Row(
              children: [
                AppleSquircleClip(
                  radius: 14,
                  child: Image.asset(
                    'assets/images/logo/logo_rounded.png',
                    width: 56,
                    height: 56,
                    filterQuality: FilterQuality.medium,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kazumi 影院',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '个人追番空间与播放偏好设置',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: textSecondary.withValues(alpha: 0.7),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AppleStatsStrip extends StatelessWidget {
  const _AppleStatsStrip({
    required this.bangumiCount,
    required this.episodeCount,
    required this.downloadCount,
  });

  final int bangumiCount;
  final int episodeCount;
  final int downloadCount;

  @override
  Widget build(BuildContext context) {
    final sep = AppleTvColors.separator(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: AppleTvColors.cardBg(context),
        shape: AppleSquircleBorder.circular(
          16,
          side: BorderSide(
            color: AppleTvColors.glassBorder(context),
            width: 0.7,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Expanded(
                child: _AppleStatItem(value: '$bangumiCount', label: '看过番剧'),
              ),
              VerticalDivider(width: 1, thickness: 0.7, color: sep),
              Expanded(
                child: _AppleStatItem(value: '$episodeCount', label: '观看集数'),
              ),
              VerticalDivider(width: 1, thickness: 0.7, color: sep),
              Expanded(
                child: _AppleStatItem(value: '$downloadCount', label: '下载任务'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppleStatItem extends StatelessWidget {
  const _AppleStatItem({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
            color: AppleTvColors.textPrimary(context),
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            color: AppleTvColors.textSecondary(context),
          ),
        ),
      ],
    );
  }
}

class _AppleSettingsSectionHeader extends StatelessWidget {
  const _AppleSettingsSectionHeader({
    required this.title,
    required this.color,
  });

  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16),
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: color,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }
}

class _AppleGroupedCard extends StatelessWidget {
  const _AppleGroupedCard({required this.rows});

  final List<_AppleSettingsRow> rows;

  @override
  Widget build(BuildContext context) {
    final sep = AppleTvColors.separator(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: AppleTvColors.cardBg(context),
        shape: AppleSquircleBorder.circular(
          16,
          side: BorderSide(
            color: AppleTvColors.glassBorder(context),
            width: 0.7,
          ),
        ),
      ),
      child: AppleSquircleClip(
        radius: 16,
        child: Column(
          children: [
            for (int i = 0; i < rows.length; i++) ...[
              if (i > 0)
                Padding(
                  padding: const EdgeInsets.only(left: 60),
                  child: Divider(height: 0.7, thickness: 0.7, color: sep),
                ),
              rows[i],
            ],
          ],
        ),
      ),
    );
  }
}

class _AppleSettingsRow extends StatefulWidget {
  const _AppleSettingsRow({
    required this.icon,
    required this.badgeColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color badgeColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  State<_AppleSettingsRow> createState() => _AppleSettingsRowState();
}

class _AppleSettingsRowState extends State<_AppleSettingsRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final textPrimary = AppleTvColors.textPrimary(context);
    final textSecondary = AppleTvColors.textSecondary(context);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          color: _hovered
              ? AppleTvColors.subtleHover(context)
              : Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: ShapeDecoration(
                  color: widget.badgeColor,
                  shape: AppleSquircleBorder.circular(8),
                ),
                alignment: Alignment.center,
                child: Icon(widget.icon, size: 17, color: Colors.white),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w500,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      widget.subtitle,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: textSecondary.withValues(alpha: 0.65),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
