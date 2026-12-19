import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:kazumi/bean/appbar/apple_tv_shell_chrome.dart';
import 'package:kazumi/bean/appbar/win11_shell_chrome.dart';
import 'package:kazumi/utils/win11_theme.dart';
import 'package:kazumi/bean/widget/bangumi_mirror_error_widget.dart';
import 'package:kazumi/bean/widget/kazumi_menu.dart';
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
    return Scaffold(
      body: CustomScrollView(
        controller: scrollController,
        slivers: [
          buildSliverAppBar(),
          SliverToBoxAdapter(
            child: Observer(
              builder: (_) => AnimatedOpacity(
                opacity: popularController.isLoadingMore ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 300),
                child: popularController.isLoadingMore
                    ? const LinearProgressIndicator(minHeight: 4)
                    : const SizedBox(height: 4),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Observer(
              builder: (_) {
                if (!Platform.isWindows || popularController.isTimeOut) {
                  return const SizedBox.shrink();
                }
                final items = popularController.currentTag == ''
                    ? popularController.trendList
                    : popularController.bangumiList;
                if (items.isEmpty) return const SizedBox.shrink();
                return AppleTvSpotlightBanner(
                  items: items.take(5).toList(),
                  onOpen: (item) =>
                      context.pushNamed('/info/', arguments: item),
                );
              },
            ),
          ),
          if (Platform.isWindows)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(30, 4, 30, 10),
                child: Observer(
                  builder: (_) {
                    final label = popularController.currentTag == ''
                        ? '全部热门'
                        : popularController.currentTag;
                    return Text(
                      label,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                            color: AppleTvColors.textPrimary(context),
                          ),
                    );
                  },
                ),
              ),
            ),
          SliverPadding(
              padding: EdgeInsets.fromLTRB(
                  Platform.isWindows ? 20 : StyleString.cardSpace,
                  0,
                  Platform.isWindows ? 20 : StyleString.cardSpace,
                  Platform.isWindows ? 36 : 0),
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
              })),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => scrollController.animateTo(0,
            duration: const Duration(milliseconds: 350), curve: Curves.easeOut),
        child: const Icon(Icons.arrow_upward),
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
    final usableWidth = width - (isAppleTv ? 60.0 : 16.0);
    final tileWidth = (usableWidth - spacing * (crossCount - 1)) / crossCount;
    return SliverPadding(
      padding: EdgeInsets.all(horizontalPad),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          // 行间距
          mainAxisSpacing: isAppleTv ? 24 : StyleString.cardSpace - 2,
          // 列间距
          crossAxisSpacing: spacing,
          // 列数
          crossAxisCount: crossCount,
          mainAxisExtent: (isAppleTv ? tileWidth : width / crossCount) / 0.65 +
              MediaQuery.textScalerOf(context).scale(isAppleTv ? 48.0 : 32.0),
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
    final isWin11Shell =
        Platform.isWindows && Win11ShellScope.isInside(context);
    final expandedHeight = isWin11Shell ? 64.0 : 120.0;
    return SliverAppBar(
      pinned: true,
      stretch: !isWin11Shell,
      expandedHeight: expandedHeight,
      toolbarHeight: isWin11Shell ? 64.0 : kToolbarHeight,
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
              final double maxExtent =
                  expandedHeight - MediaQuery.of(context).padding.top;
              final denom = maxExtent - kToolbarHeight;
              final t = isWin11Shell || denom <= 0
                  ? 1.0
                  : (1 - ((constraints.maxHeight - kToolbarHeight) / denom))
                      .clamp(0.0, 1.0);
              final fontWeight = isWin11Shell
                  ? FontWeight.w600
                  : (t < 0.5 ? FontWeight.w700 : FontWeight.w500);
              final fontSize = isWin11Shell ? 22.0 : lerpDouble(28, 20, t)!;
              return Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.only(
                      left: isWin11Shell ? 28 : 16,
                      top: 8,
                      bottom: 8,
                      right: 60),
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
                                  isTrend ? '热门番组' : popularController.currentTag,
                                  style: theme.textTheme.headlineMedium!.copyWith(
                                    fontWeight: fontWeight,
                                    fontSize: fontSize,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(Icons.keyboard_arrow_down,
                                    size: fontSize, color: theme.iconTheme.color),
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
