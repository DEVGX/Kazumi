import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:kazumi/utils/apple_squircle.dart';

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

    // Apple TV floating frosted-glass capsule control bar (cubic Bézier squircle).
    final highContrast = MediaQuery.highContrastOf(context);
    final glassBox = DecoratedBox(
      decoration: ShapeDecoration(
        color: highContrast
            ? const Color(0xFF141416)
            : const Color(0xFF141416).withValues(alpha: 0.64),
        shape: AppleSquircleBorder.circular(
          18,
          side: BorderSide(
            color: Colors.white.withValues(alpha: highContrast ? 0.36 : 0.14),
            width: highContrast ? 1.2 : 0.9,
          ),
        ),
        shadows: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.42),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 10, 8, 4),
        child: content,
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
      child: highContrast
          ? glassBox
          : AppleSquircleClip(
              radius: 18,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: glassBox,
              ),
            ),
    );
  }
}
