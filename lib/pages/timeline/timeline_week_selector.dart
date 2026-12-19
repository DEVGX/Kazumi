part of 'timeline_page.dart';

class _TimelineWeekSelector extends StatelessWidget {
  const _TimelineWeekSelector({
    required this.counts,
    this.todayIndex,
    this.isLoading = false,
  });

  final List<int> counts;
  final int? todayIndex;
  final bool isLoading;

  static const _weekdays = ['一', '二', '三', '四', '五', '六', '日'];

  static double heightFor(TextScaler scaler) =>
      40 + scaler.scale(20) + scaler.scale(16);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final scaler = MediaQuery.textScalerOf(context);
    final isAppleTv = Platform.isWindows;
    final isDark = AppleTvColors.isDark(context);

    return LayoutBuilder(builder: (context, constraints) {
      final minTabWidth = (scaler.scale(14) * 2 + 16).clamp(48.0, 112.0);
      final scrollable = constraints.maxWidth - 8 < minTabWidth * 7;

      final trackColor = isAppleTv
          ? AppleTvColors.controlFill(context)
          : colors.surfaceContainerLow;
      final thumbColor = isAppleTv
          ? (isDark ? const Color(0xFF3A3A3C) : Colors.white)
          : colors.primary;
      final labelColor = isAppleTv
          ? (isDark ? Colors.white : Colors.black)
          : colors.onPrimary;

      return DecoratedBox(
        decoration: ShapeDecoration(
          color: trackColor,
          shape: isAppleTv
              ? AppleSquircleBorder.circular(
                  14,
                  side: BorderSide(
                    color: AppleTvColors.glassBorder(context),
                    width: 0.7,
                  ),
                )
              : const StadiumBorder(),
        ),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: TabBar(
            isScrollable: scrollable,
            tabAlignment: scrollable ? TabAlignment.start : TabAlignment.fill,
            dividerHeight: 0,
            indicatorSize: TabBarIndicatorSize.tab,
            indicator: ShapeDecoration(
              color: thumbColor,
              shape: isAppleTv
                  ? AppleSquircleBorder.circular(11)
                  : RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
              shadows: isAppleTv
                  ? [
                      BoxShadow(
                        color:
                            Colors.black.withValues(alpha: isDark ? 0.42 : 0.10),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            indicatorAnimation: isAppleTv
                ? TabIndicatorAnimation.linear
                : TabIndicatorAnimation.elastic,
            labelColor: labelColor,
            unselectedLabelColor: isAppleTv
                ? AppleTvColors.textSecondary(context)
                : colors.onSurfaceVariant,
            labelPadding: const EdgeInsets.symmetric(horizontal: 4),
            labelStyle: theme.textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w700),
            unselectedLabelStyle: theme.textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w500),
            overlayColor: const WidgetStatePropertyAll(Colors.transparent),
            splashFactory: NoSplash.splashFactory,
            tabs: [
              for (var day = 0; day < 7; day++)
                Tab(
                  height: heightFor(scaler) - 8,
                  child: Semantics(
                    label: '星期${_weekdays[day]}'
                        '${day == todayIndex ? '，今天' : ''}'
                        '${isLoading ? '，加载中' : '，${counts[day]}部'}',
                    excludeSemantics: true,
                    child: SizedBox(
                      width: scrollable ? minTabWidth : null,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (day == todayIndex) ...[
                                Container(
                                  width: 5,
                                  height: 5,
                                  margin: const EdgeInsets.only(right: 5),
                                  decoration: BoxDecoration(
                                    color: AppleTvColors.accentDark,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                              Text(
                                day == todayIndex ? '今天' : '周${_weekdays[day]}',
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            isLoading ? '—' : '${counts[day]} 部',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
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
      );
    });
  }
}
