part of 'collect_library_view.dart';

class _CollectCategories extends StatelessWidget {
  const _CollectCategories({
    required this.controller,
    required this.selected,
    required this.count,
  });

  final TabController controller;
  final ValueListenable<CollectType?> selected;
  final int Function(CollectType?) count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isAppleTv = Platform.isWindows;
    final isDark = AppleTvColors.isDark(context);

    final labelStyle = theme.textTheme.titleSmall?.copyWith(
      fontWeight: FontWeight.w500,
      fontSize: isAppleTv ? 13.5 : null,
    );

    final tabBar = TabBar(
      key: const PageStorageKey('collect-filter-strip'),
      controller: controller,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      dividerHeight: 0,
      indicatorSize: TabBarIndicatorSize.tab,
      indicatorPadding: EdgeInsets.symmetric(horizontal: isAppleTv ? 0 : 2),
      indicator: isAppleTv
          ? ShapeDecoration(
              color: isDark ? const Color(0xFF3A3A3C) : Colors.white,
              shape: AppleSquircleBorder.circular(9),
              shadows: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.42 : 0.10),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            )
          : BoxDecoration(
              color: colors.primary,
              borderRadius: BorderRadius.circular(24),
            ),
      indicatorAnimation: isAppleTv
          ? TabIndicatorAnimation.linear
          : TabIndicatorAnimation.elastic,
      labelColor: isAppleTv
          ? (isDark ? Colors.white : Colors.black)
          : colors.onPrimary,
      unselectedLabelColor: isAppleTv
          ? AppleTvColors.textSecondary(context)
          : colors.onSurfaceVariant,
      labelStyle: labelStyle,
      unselectedLabelStyle: labelStyle,
      labelPadding: const EdgeInsets.symmetric(horizontal: 2),
      splashFactory: NoSplash.splashFactory,
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      tabs: [
        for (final type in _collectCategories)
          Tab(
            height: isAppleTv ? 38 : 48,
            child: Semantics(
              label: '${type?.label ?? '全部'}，${count(type)} 部',
              excludeSemantics: true,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: isAppleTv ? 58 : 64),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: isAppleTv ? 14 : 16),
                  child: ValueListenableBuilder(
                    valueListenable: selected,
                    builder: (context, value, _) => Text(
                      type?.label ?? '全部',
                      textAlign: TextAlign.center,
                      style: value == type
                          ? const TextStyle(fontWeight: FontWeight.w700)
                          : null,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );

    if (!isAppleTv) return tabBar;

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: AppleTvColors.controlFill(context),
          shape: AppleSquircleBorder.circular(
            12,
            side: BorderSide(
              color: AppleTvColors.glassBorder(context),
              width: 0.7,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: tabBar,
        ),
      ),
    );
  }
}

class _CollectLayoutSwitch extends StatelessWidget {
  const _CollectLayoutSwitch({required this.value, required this.onChanged});

  final CollectLayout value;
  final ValueChanged<CollectLayout> onChanged;

  @override
  Widget build(BuildContext context) {
    if (!Platform.isWindows) {
      return ConnectedButtonGroup<CollectLayout>(
        expanded: false,
        segments: [
          for (final layout in [CollectLayout.cards, CollectLayout.list])
            ButtonSegment(
              value: layout,
              tooltip: '${layout.label}布局',
              icon: Icon(layout == CollectLayout.list
                  ? Icons.view_list_rounded
                  : Icons.grid_view_rounded),
            ),
        ],
        selected: value,
        onSelected: onChanged,
      );
    }

    final isDark = AppleTvColors.isDark(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: AppleTvColors.controlFill(context),
        shape: AppleSquircleBorder.circular(
          10,
          side: BorderSide(
            color: AppleTvColors.glassBorder(context),
            width: 0.7,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final layout in [CollectLayout.cards, CollectLayout.list])
              _AppleSegmentIconButton(
                tooltip: '${layout.label}布局',
                icon: layout == CollectLayout.list
                    ? Icons.view_list_rounded
                    : Icons.grid_view_rounded,
                selected: value == layout,
                isDark: isDark,
                onTap: () => onChanged(layout),
              ),
          ],
        ),
      ),
    );
  }
}

class _AppleSegmentIconButton extends StatelessWidget {
  const _AppleSegmentIconButton({
    required this.tooltip,
    required this.icon,
    required this.selected,
    required this.isDark,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 38,
            height: 32,
            decoration: ShapeDecoration(
              color: selected
                  ? (isDark ? const Color(0xFF3A3A3C) : Colors.white)
                  : Colors.transparent,
              shape: AppleSquircleBorder.circular(7),
              shadows: selected
                  ? [
                      BoxShadow(
                        color:
                            Colors.black.withValues(alpha: isDark ? 0.35 : 0.09),
                        blurRadius: 6,
                        offset: const Offset(0, 1),
                      ),
                    ]
                  : null,
            ),
            alignment: Alignment.center,
            child: Icon(
              icon,
              size: 16,
              color: selected
                  ? (isDark ? Colors.white : Colors.black)
                  : AppleTvColors.textSecondary(context),
            ),
          ),
        ),
      ),
    );
  }
}

class _CollectSortMenu extends StatelessWidget {
  const _CollectSortMenu({
    required this.value,
    required this.showLabel,
    required this.onChanged,
  });

  final CollectSort value;
  final bool showLabel;
  final ValueChanged<CollectSort> onChanged;

  @override
  Widget build(BuildContext context) {
    final isAppleTv = Platform.isWindows;
    return KazumiMenuButton(
      menuChildren: [
        for (final sort in CollectSort.values)
          KazumiMenuItem(
            selected: value == sort,
            onPressed: () => onChanged(sort),
            label: sort.label,
          ),
      ],
      builder: (context, toggle) {
        if (isAppleTv) {
          return Tooltip(
            message: '排序：${value.label}',
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: toggle,
                child: Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: ShapeDecoration(
                    color: AppleTvColors.controlFill(context),
                    shape: AppleSquircleBorder.circular(
                      10,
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
                        Icons.swap_vert_rounded,
                        size: 16,
                        color: AppleTvColors.textSecondary(context),
                      ),
                      if (showLabel) ...[
                        const SizedBox(width: 5),
                        Text(
                          value.label,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppleTvColors.textPrimary(context),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        }
        return Tooltip(
          message: '排序：${value.label}',
          child: showLabel
              ? TextButton.icon(
                  onPressed: toggle,
                  style: TextButton.styleFrom(
                    foregroundColor:
                        Theme.of(context).colorScheme.onSurfaceVariant,
                    minimumSize: const Size(48, 48),
                  ),
                  icon: const Icon(Icons.sort_rounded, size: 20),
                  label: Text(value.label),
                )
              : IconButton(
                  onPressed: toggle,
                  icon: const Icon(Icons.sort_rounded),
                ),
        );
      },
    );
  }
}
