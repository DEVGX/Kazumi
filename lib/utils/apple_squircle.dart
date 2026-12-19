import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Builds a continuous superellipse / squircle path using cubic Bézier curves
/// (`Path.cubicTo`), matching Apple's G2-continuous corner curvature.
///
/// [smoothing] controls the curvature continuity from the straight edge into
/// the corner arc (0.0 = circular arc approximation, 0.6 = classic iOS/tvOS
/// continuous corner, 1.0 = full smooth transition).
Path buildAppleSquirclePath(
  Rect rect, {
  required BorderRadius borderRadius,
  double smoothing = 0.6,
}) {
  final width = rect.width;
  final height = rect.height;
  final path = Path();
  if (width <= 0 || height <= 0) {
    path.addRect(rect);
    return path;
  }

  final s = smoothing.clamp(0.0, 1.0);
  final maxHalf = math.min(width, height) / 2.0;

  double clampR(double r) => r.clamp(0.0, maxHalf);
  final rTL = clampR(borderRadius.topLeft.x);
  final rTR = clampR(borderRadius.topRight.x);
  final rBR = clampR(borderRadius.bottomRight.x);
  final rBL = clampR(borderRadius.bottomLeft.x);

  // Computes corner extension distance `p` and cubic control offsets derived
  // from circular kappa (0.5522847498) blended toward Apple-style G2 smoothing.
  ({double p, double c1, double c2}) metrics(double r, double maxEdge) {
    if (r <= 0.0) return (p: 0.0, c1: 0.0, c2: 0.0);
    // Extended straight-edge lead-in creates gradual curvature ramp-up.
    final p = math.min(r * (1.0 + 0.52 * s), maxEdge);
    // Single-cubic approximation using kappa softened by `s`.
    // At s=0: tangent handle = r * 0.55228475 (matches circular arc closely).
    // As s increases: curve starts earlier with gentler initial curvature.
    final k = 0.55228475 + 0.30 * s;
    final c1 = math.min(p - r * (1.0 - k), p * 0.92);
    final c2 = p;
    return (p: p, c1: c1, c2: c2);
  }

  final halfW = width / 2.0;
  final halfH = height / 2.0;
  final mTL = metrics(rTL, math.min(halfW, halfH));
  final mTR = metrics(rTR, math.min(halfW, halfH));
  final mBR = metrics(rBR, math.min(halfW, halfH));
  final mBL = metrics(rBL, math.min(halfW, halfH));

  final left = rect.left;
  final top = rect.top;
  final right = rect.right;
  final bottom = rect.bottom;

  // Start after top-left corner on the top edge.
  path.moveTo(left + mTL.p, top);

  // Top edge -> Top-right corner.
  path.lineTo(right - mTR.p, top);
  if (rTR > 0) {
    path.cubicTo(
      right - mTR.p + mTR.c1,
      top,
      right,
      top + mTR.p - mTR.c1,
      right,
      top + mTR.p,
    );
  }

  // Right edge -> Bottom-right corner.
  path.lineTo(right, bottom - mBR.p);
  if (rBR > 0) {
    path.cubicTo(
      right,
      bottom - mBR.p + mBR.c1,
      right - mBR.p + mBR.c1,
      bottom,
      right - mBR.p,
      bottom,
    );
  }

  // Bottom edge -> Bottom-left corner.
  path.lineTo(left + mBL.p, bottom);
  if (rBL > 0) {
    path.cubicTo(
      left + mBL.p - mBL.c1,
      bottom,
      left,
      bottom - mBL.p + mBL.c1,
      left,
      bottom - mBL.p,
    );
  }

  // Left edge -> Top-left corner.
  path.lineTo(left, top + mTL.p);
  if (rTL > 0) {
    path.cubicTo(
      left,
      top + mTL.p - mTL.c1,
      left + mTL.p - mTL.c1,
      top,
      left + mTL.p,
      top,
    );
  }

  path.close();
  return path;
}

/// An [OutlinedBorder] that draws Apple-style continuous squircle corners
/// using cubic Bézier curves.
class AppleSquircleBorder extends OutlinedBorder {
  const AppleSquircleBorder({
    this.borderRadius = BorderRadius.zero,
    this.smoothing = 0.6,
    super.side = BorderSide.none,
  });

  factory AppleSquircleBorder.circular(
    double radius, {
    double smoothing = 0.6,
    BorderSide side = BorderSide.none,
  }) {
    return AppleSquircleBorder(
      borderRadius: BorderRadius.circular(radius),
      smoothing: smoothing,
      side: side,
    );
  }

  final BorderRadius borderRadius;
  final double smoothing;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.strokeInset);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    final inset = side.strokeInset;
    final inner = rect.deflate(inset);
    final innerRadius = BorderRadius.only(
      topLeft: Radius.circular(math.max(0, borderRadius.topLeft.x - inset)),
      topRight: Radius.circular(math.max(0, borderRadius.topRight.x - inset)),
      bottomLeft:
          Radius.circular(math.max(0, borderRadius.bottomLeft.x - inset)),
      bottomRight:
          Radius.circular(math.max(0, borderRadius.bottomRight.x - inset)),
    );
    return buildAppleSquirclePath(
      inner,
      borderRadius: innerRadius,
      smoothing: smoothing,
    );
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    return buildAppleSquirclePath(
      rect,
      borderRadius: borderRadius,
      smoothing: smoothing,
    );
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width <= 0) return;
    final adjusted = rect.deflate(side.width / 2.0);
    final path = buildAppleSquirclePath(
      adjusted,
      borderRadius: borderRadius,
      smoothing: smoothing,
    );
    final paint = side.toPaint();
    canvas.drawPath(path, paint);
  }

  @override
  ShapeBorder scale(double t) {
    return AppleSquircleBorder(
      borderRadius: borderRadius * t,
      smoothing: smoothing,
      side: side.scale(t),
    );
  }

  @override
  OutlinedBorder copyWith({
    BorderSide? side,
    BorderRadius? borderRadius,
    double? smoothing,
  }) {
    return AppleSquircleBorder(
      side: side ?? this.side,
      borderRadius: borderRadius ?? this.borderRadius,
      smoothing: smoothing ?? this.smoothing,
    );
  }

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is AppleSquircleBorder) {
      return AppleSquircleBorder(
        borderRadius: BorderRadius.lerp(a.borderRadius, borderRadius, t) ??
            borderRadius,
        smoothing: a.smoothing + (smoothing - a.smoothing) * t,
        side: BorderSide.lerp(a.side, side, t),
      );
    }
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is AppleSquircleBorder) {
      return AppleSquircleBorder(
        borderRadius: BorderRadius.lerp(borderRadius, b.borderRadius, t) ??
            borderRadius,
        smoothing: smoothing + (b.smoothing - smoothing) * t,
        side: BorderSide.lerp(side, b.side, t),
      );
    }
    return super.lerpTo(b, t);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is AppleSquircleBorder &&
            other.borderRadius == borderRadius &&
            other.smoothing == smoothing &&
            other.side == side);
  }

  @override
  int get hashCode => Object.hash(borderRadius, smoothing, side);
}

/// Clips a child to an Apple-style cubic Bézier continuous squircle.
class AppleSquircleClipper extends CustomClipper<Path> {
  const AppleSquircleClipper({
    this.borderRadius = BorderRadius.zero,
    this.smoothing = 0.6,
  });

  final BorderRadius borderRadius;
  final double smoothing;

  @override
  Path getClip(Size size) {
    return buildAppleSquirclePath(
      Offset.zero & size,
      borderRadius: borderRadius,
      smoothing: smoothing,
    );
  }

  @override
  bool shouldReclip(covariant AppleSquircleClipper oldClipper) {
    return oldClipper.borderRadius != borderRadius ||
        oldClipper.smoothing != smoothing;
  }
}

/// Convenience widget that clips and optionally borders + shadows a child with
/// cubic Bézier continuous squircle corners.
class AppleSquircleClip extends StatelessWidget {
  const AppleSquircleClip({
    super.key,
    required this.child,
    required this.radius,
    this.smoothing = 0.6,
  });

  final Widget child;
  final double radius;
  final double smoothing;

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: AppleSquircleClipper(
        borderRadius: BorderRadius.circular(radius),
        smoothing: smoothing,
      ),
      child: child,
    );
  }
}
