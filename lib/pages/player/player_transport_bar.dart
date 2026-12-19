import 'dart:io';

import 'package:flutter/material.dart';
import 'package:kazumi/bean/appbar/apple_tv_shell_chrome.dart';

enum PlayerTimeLabelPlacement {
  aboveProgress,
  besideProgress,
  afterPlaybackButtons;

  static PlayerTimeLabelPlacement forViewport(Size viewport,
      {required bool desktop}) {
    if (desktop) return afterPlaybackButtons;
    final hasRoomForSideLabels = viewport.shortestSide >= 600 &&
        viewport.shortestSide / viewport.longestSide >= 9 / 16;
    return hasRoomForSideLabels ? besideProgress : aboveProgress;
  }
}

class PlayerTransportBar extends StatelessWidget {
  const PlayerTransportBar({
    super.key,
    required this.compact,
    required this.playPause,
    required this.nextEpisode,
    required this.progressBuilder,
    required this.timeLabel,
    required this.timePlacement,
    required this.controls,
    required this.fullscreen,
  });

  final bool compact;
  final Widget playPause;
  final Widget nextEpisode;
  final Widget Function({required bool sideLabels}) progressBuilder;
  final Widget timeLabel;
  final PlayerTimeLabelPlacement timePlacement;
  final Widget controls;
  final Widget fullscreen;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Row(children: [
        playPause,
        Expanded(child: progressBuilder(sideLabels: false)),
        timeLabel,
        fullscreen,
      ]);
    }

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (timePlacement == PlayerTimeLabelPlacement.aboveProgress)
          Padding(
            padding: const EdgeInsets.only(left: 10, bottom: 10),
            child: timeLabel,
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: progressBuilder(
            sideLabels:
                timePlacement == PlayerTimeLabelPlacement.besideProgress,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(children: [
            playPause,
            nextEpisode,
            if (timePlacement == PlayerTimeLabelPlacement.afterPlaybackButtons)
              Padding(
                padding: const EdgeInsets.only(left: 10),
                child: timeLabel,
              ),
            Expanded(child: controls),
            fullscreen,
          ]),
        ),
        if (timePlacement != PlayerTimeLabelPlacement.aboveProgress)
          const SizedBox(height: 6),
      ],
    );

    if (!Platform.isWindows) return content;

    // Stronger Apple TV Liquid Glass floating transport bar.
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 16),
      child: AppleLiquidGlassSurface(
        borderRadius: 20,
        blurSigma: 26,
        overMedia: true,
        showTopSheen: true,
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 4),
        child: content,
      ),
    );
  }
}
