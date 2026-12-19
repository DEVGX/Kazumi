import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:kazumi/bean/appbar/apple_tv_shell_chrome.dart';
import 'package:kazumi/bean/appbar/win11_shell_chrome.dart';
import 'package:kazumi/bean/widget/bangumi_mirror_error_widget.dart';
import 'package:kazumi/bean/widget/kazumi_menu.dart';
import 'package:kazumi/bean/widget/loading_indicator.dart';
import 'package:kazumi/modules/bangumi/bangumi_item.dart';
import 'package:kazumi/pages/popular/popular_controller.dart';
import 'package:kazumi/bean/card/bangumi_card.dart';
import 'package:kazumi/utils/constants.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:window_manager/window_manager.dart';
import 'package:kazumi/services/logging/logger.dart';
import 'package:kazumi/services/platform/desktop_window_config.dart';
import 'package:kazumi/bean/appbar/drag_to_move_bar.dart' as dtb;
import 'package:kazumi/utils/device.dart';
import 'package:kazumi/utils/win11_theme.dart';

class PopularPage extends StatefulWidget {
  const PopularPage({
    super.key,
    required this.controller,
  });

  final PopularController controller;

  @override
  State<PopularPage> createState() => _PopularPageState();
}

class _PopularPageState extends State<PopularPage> {
  late final ScrollController scrollController;
  PopularController get popularController => widget.controller;

  @override
  void initState() {
    super.initState();
    scrollController = ScrollController(
      initialScrollOffset: popularController.scrollOffset,
    );
    scrollController.addListener(scrollListener);
    if (popularController.trendList.isEmpty) {
      popularController.queryBangumiByTrend();
    }
  }

  @override
  void dispose() {
    scrollController.removeListener(scrollListener);
    scrollController.dispose();
    super.dispose();
  }

  void scrollListener() {
    popularController.scrollOffset = scrollController.offset;
    if (scrollController.position.pixels >=
            scrollController.position.maxScrollExtent - 200 &&
        !popularController.isLoadingMore) {
      KazumiLogger()
          .i('PopularPageController: Fetching next recommendation batch');
      if (popularController.currentTag != '') {
        popularController.queryBangumiByTag();
      } else {
        popularController.queryBangumiByTrend();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAppleTv = Platform.isWindows && Win11ShellScope.isInside(context);
    return Scaffold(
      body: CustomScrollView(
        controller: scrollController,
        slivers: [
          if (!isAppleTv) buildSliverAppBar(),
          if (!isAppleTv)
            SliverToBoxAdapter(
              child: Observer(
                builder: (_) => AnimatedOpacity(
                  opacity: popularController.isLoadingMore ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 250),
                  child: popularController.isLoadingMore
                      ? const LinearProgressIndicator(minHeight: 3)
                      : const SizedBox(height: 4),
                ),
              ),
            ),
          // Full-bleed tvOS Watch Now editorial layout: edge-to-edge hero under
          // floating Liquid Glass nav -> curated horizontal shelves -> browse grid.
          if (isAppleTv)
            SliverToBoxAdapter(
              child: Observer(
                builder: (_) {
                  if (popularController.isTimeOut) {
                    return const SizedBox(height: 84);
                  }
                  final items = popularController.currentTag == ''
                      ? popularController.trendList
                      : popularController.bangumiList;
                  if (items.isEmpty) {
                    return const SizedBox(
                      height: 380,
                      child: Center(child: LoadingIndicator(size: 36)),
                    );
                  }

                  final showCuratedShelves =
                      popularController.currentTag == '' && items.length >= 10;
                  final topRated = showCuratedShelves
                      ? (List<BangumiItem>.from(items)
                            ..sort((a, b) =>
                                b.ratingScore.compareTo(a.ratingScore)))
                          .where((e) => e.ratingScore > 0)
                          .take(10)
                          .toList()
                      : const <BangumiItem>[];
                  final latest = showCuratedShelves
                      ? (List<BangumiItem>.from(items)
                            ..sort((a, b) => b.airDate.compareTo(a.airDate)))
                          .take(10)
                          .toList()
                      : const <BangumiItem>[];
                  final sidePad =
                      MediaQuery.sizeOf(context).width >= 1100 ? 44.0 : 32.0;
                  final heroHeight = (MediaQuery.sizeOf(context).height * 0.66)
                      .clamp(480.0, 600.0)
                      .roundToDouble();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Tuck the first shelf heading smoothly into the hero's
                      // lower ease-out fade skirt so there is zero hard seam.
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          AppleTvFullBleedHero(
                            items: items.take(5).toList(),
                            onOpen: (item) =>
                                context.pushNamed('/info/', arguments: item),
                          ),
                          if (topRated.length >= 4)
                            Padding(
                              padding: EdgeInsets.only(top: heroHeight - 40),
                              child: _AppleTvShelf(
                                title: '高分精选',
                                subtitle: '口碑最高的当下佳作',
                                items: topRated,
                                sidePadding: sidePad,
                                ranked: true,
                                alwaysShowRating: true,
                              ),
                            ),
                        ],
                      ),
                      if (topRated.length >= 4)
                        const SizedBox(height: 32)
                      else
                        const SizedBox(height: 12),
                      if (latest.length >= 4) ...[
                        _AppleTvShelf(
                          title: '最新放送',
                          subtitle: '近期上线更新番剧',
                          items: latest,
                          sidePadding: sidePad,
                        ),
                        const SizedBox(height: 32),
                      ],
                      Padding(
                        padding: EdgeInsets.fromLTRB(sidePad, 4, sidePad, 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    popularController.currentTag == ''
                                        ? '探索全部'
                                        : popularController.currentTag,
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.5,
                                      color: AppleTvColors.textPrimary(context),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    popularController.currentTag == ''
                                        ? '按热度浏览更多番剧'
                                        : '当前分类筛选结果',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      color:
                                          AppleTvColors.textSecondary(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _buildAppleTagFilter(),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              isAppleTv ? 22 : StyleString.cardSpace,
              0,
              isAppleTv ? 22 : StyleString.cardSpace,
              isAppleTv ? 40 : 0,
            ),
            sliver: Observer(builder: (_) {
              if (popularController.isTimeOut) {
                return SliverToBoxAdapter(
                  child: SizedBox(
                    height: 400,
                    child: BangumiMirrorErrorWidget(
                      onRetry: () {
                        if (popularController.trendList.isEmpty) {
                          popularController.queryBangumiByTrend();
                        } else {
                          popularController.queryBangumiByTag();
                        }
                      },
                      onSettingsReturned: () {
                        if (mounted) {
                          setState(() {});
                        }
                      },
                    ),
                  ),
                );
              }
              return contentGrid(
                (popularController.currentTag == '')
                    ? popularController.trendList
                    : popularController.bangumiList,
              );
            }),
          ),
        ],
      ),
      floatingActionButton: isAppleTv
          ? AppleLiquidGlassCircleButton(
              tooltip: '返回顶部',
              icon: Icons.arrow_upward_rounded,
              size: 42,
              iconSize: 19,
              onTap: () => scrollController.animateTo(
                0,
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
              ),
            )
          : FloatingActionButton(
              tooltip: '返回顶部',
              onPressed: () => scrollController.animateTo(0,
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOut),
              child: const Icon(Icons.arrow_upward_rounded),
            ),
    );
  }

  Widget _buildAppleTagFilter() {
    final isTrend = popularController.currentTag == '';
    return KazumiMenuButton(
      animated: true,
      style: const MenuStyle(
        maximumSize: WidgetStatePropertyAll(Size(220, 360)),
      ),
      menuChildren: [
        for (final tag in ['', ...defaultAnimeTags])
          KazumiMenuItem(
            label: tag.isEmpty ? '全部热门' : tag,
            selected: tag == popularController.currentTag,
            onPressed: () => _selectTag(tag),
          ),
      ],
      builder: (context, toggle) => MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: toggle,
          child: AppleLiquidGlassSurface(
            borderRadius: 999,
            blurSigma: 20,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.tune_rounded,
                  size: 15,
                  color: AppleTvColors.textSecondary(context),
                ),
                const SizedBox(width: 6),
                Text(
                  isTrend ? '分类筛选' : popularController.currentTag,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppleTvColors.textPrimary(context),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 16,
                  color: AppleTvColors.textSecondary(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget contentGrid(List<BangumiItem> bangumiList) {
    final isAppleTv = Platform.isWindows;
    final width = MediaQuery.sizeOf(context).width;
    int crossCount = 3;
    if (width > LayoutBreakpoint.compact['width']!) {
      crossCount = isAppleTv ? 4 : 5;
    }
    if (width > LayoutBreakpoint.medium['width']!) {
      crossCount = isAppleTv ? 5 : 6;
    }
    if (isAppleTv && width > 1280) {
      crossCount = 6;
    }
    final horizontalPad = isAppleTv ? 10.0 : 8.0;
    final spacing = isAppleTv ? 20.0 : StyleString.cardSpace;
    final usableWidth = width - (isAppleTv ? 64.0 : 16.0);
    final tileWidth = (usableWidth - spacing * (crossCount - 1)) / crossCount;
    return SliverPadding(
      padding: EdgeInsets.all(horizontalPad),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          mainAxisSpacing: isAppleTv ? 24 : StyleString.cardSpace - 2,
          crossAxisSpacing: spacing,
          crossAxisCount: crossCount,
          mainAxisExtent: (isAppleTv ? tileWidth : width / crossCount) / 0.65 +
              MediaQuery.textScalerOf(context).scale(isAppleTv ? 50.0 : 32.0),
        ),
        delegate: SliverChildBuilderDelegate(
          (BuildContext context, int index) {
            return bangumiList.isNotEmpty
                ? BangumiCardV(bangumiItem: bangumiList[index])
                : null;
          },
          childCount: bangumiList.isNotEmpty ? bangumiList.length : 10,
        ),
      ),
    );
  }

  Widget buildSliverAppBar() {
    final theme = Theme.of(context);
    return SliverAppBar(
      pinned: true,
      stretch: true,
      expandedHeight: 120,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleSpacing: 0,
      centerTitle: false,
      backgroundColor: theme.colorScheme.surface,
      actions: buildActions(),
      title: null,
      flexibleSpace: SafeArea(
        child: dtb.DragToMoveArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double maxExtent = 120 - MediaQuery.of(context).padding.top;
              final t = (1 -
                  ((constraints.maxHeight - kToolbarHeight) /
                          (maxExtent - kToolbarHeight))
                      .clamp(0.0, 1.0));
              final fontWeight = t < 0.5 ? FontWeight.w700 : FontWeight.w500;
              final fontSize = lerpDouble(28, 20, t)!;
              return Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(
                      left: 16, top: 8, bottom: 8, right: 60),
                  child: SizedBox(
                    height: 44,
                    child: Observer(
                      builder: (_) {
                        final bool isTrend = popularController.currentTag == '';
                        return KazumiMenuButton(
                          animated: true,
                          style: const MenuStyle(
                            maximumSize: WidgetStatePropertyAll(Size(240, 350)),
                          ),
                          menuChildren: [
                            for (final tag in ['', ...defaultAnimeTags])
                              KazumiMenuItem(
                                label: tag.isEmpty ? '热门番组' : tag,
                                selected: tag == popularController.currentTag,
                                onPressed: () => _selectTag(tag),
                              ),
                          ],
                          builder: (context, toggle) => InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: toggle,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  isTrend
                                      ? '热门番组'
                                      : popularController.currentTag,
                                  style:
                                      theme.textTheme.headlineMedium!.copyWith(
                                    fontWeight: fontWeight,
                                    fontSize: fontSize,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(Icons.keyboard_arrow_down,
                                    size: fontSize,
                                    color: theme.iconTheme.color),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  List<Widget> buildActions() {
    return <Widget>[
      if (MediaQuery.of(context).orientation == Orientation.portrait)
        IconButton(
          tooltip: '搜索',
          onPressed: () => context.pushNamed('/search/'),
          icon: const Icon(Icons.search),
        ),
      IconButton(
        tooltip: '历史记录',
        onPressed: () => context.pushNamed('/settings/history/'),
        icon: const Icon(Icons.history),
      ),
      if (isDesktop() &&
          !DesktopWindowConfig.showWindowButton &&
          !Win11ShellScope.isInside(context))
        IconButton(
          tooltip: '退出',
          onPressed: () => windowManager.close(),
          icon: const Icon(Icons.close),
        ),
    ];
  }

  Future<void> _selectTag(String selected) async {
    if (!mounted || selected == popularController.currentTag) return;
    scrollController.animateTo(0,
        duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    popularController.setCurrentTag(selected);
    if (selected.isEmpty) {
      popularController.clearBangumiList();
      if (popularController.trendList.isEmpty) {
        await popularController.queryBangumiByTrend();
      }
    } else {
      await popularController.queryBangumiByTag(type: 'init');
    }
  }
}

/// Apple TV horizontal scrolling curated shelf with subtle hover scroll arrows.
class _AppleTvShelf extends StatefulWidget {
  const _AppleTvShelf({
    required this.title,
    required this.subtitle,
    required this.items,
    this.sidePadding = 32.0,
    this.ranked = false,
    this.alwaysShowRating = false,
  });

  final String title;
  final String subtitle;
  final List<BangumiItem> items;
  final double sidePadding;
  final bool ranked;
  final bool alwaysShowRating;

  @override
  State<_AppleTvShelf> createState() => _AppleTvShelfState();
}

class _AppleTvShelfState extends State<_AppleTvShelf> {
  final _scrollController = ScrollController();
  bool _hovered = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollBy(double delta) {
    if (!_scrollController.hasClients) return;
    final target = (_scrollController.offset + delta)
        .clamp(0.0, _scrollController.position.maxScrollExtent);
    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    const cardWidth = 176.0;
    const spacing = 18.0;
    final shelfHeight = cardWidth / 0.65 + 56.0;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
                widget.sidePadding, 0, widget.sidePadding, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                          color: AppleTvColors.textPrimary(context),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.subtitle,
                        style: TextStyle(
                          fontSize: 13.5,
                          color: AppleTvColors.textSecondary(context),
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 160),
                  opacity: _hovered ? 1.0 : 0.65,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppleLiquidGlassCircleButton(
                        tooltip: '向左滚动',
                        icon: Icons.chevron_left_rounded,
                        size: 36,
                        iconSize: 20,
                        onTap: () => _scrollBy(-(cardWidth + spacing) * 3),
                      ),
                      const SizedBox(width: 8),
                      AppleLiquidGlassCircleButton(
                        tooltip: '向右滚动',
                        icon: Icons.chevron_right_rounded,
                        size: 36,
                        iconSize: 20,
                        onTap: () => _scrollBy((cardWidth + spacing) * 3),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: shelfHeight,
            child: ListView.separated(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(
                  horizontal: widget.sidePadding, vertical: 8),
              itemCount: widget.items.length,
              separatorBuilder: (_, __) => const SizedBox(width: spacing),
              itemBuilder: (context, index) => SizedBox(
                width: cardWidth,
                child: BangumiCardV(
                  bangumiItem: widget.items[index],
                  rankLabel: widget.ranked ? '#${index + 1}' : null,
                  alwaysShowRating: widget.alwaysShowRating,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
