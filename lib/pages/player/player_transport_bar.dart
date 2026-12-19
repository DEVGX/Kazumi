import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';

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

    // Apple TV floating frosted-glass capsule control bar.
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFF141416).withValues(alpha: 0.62),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.14),
                width: 0.9,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.38),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 10, 8, 4),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}
