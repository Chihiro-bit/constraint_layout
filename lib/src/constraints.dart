import 'package:flutter/widgets.dart' show Axis;

import 'constraint_id.dart';
import 'dimension.dart';

/// Describes how a single child widget is positioned and sized within a
/// [ConstraintLayout].
///
/// Mirrors Android ConstraintLayout constraint attributes but adapted to
/// Flutter idioms. Use `startToStart` / `startToEnd` / `endToStart` /
/// `endToEnd` for RTL-aware layouts; fall back to `leftToLeft` / `leftToRight`
/// / `rightToLeft` / `rightToRight` when you always mean physical left/right.
///
/// ## Quick reference
/// ```dart
/// ConstraintData(
///   topToTop: parent,          // top edge aligns with parent top
///   bottomToBottom: parent,    // bottom edge aligns with parent bottom
///   startToStart: parent,      // start aligns with parent start
///   endToEnd: parent,          // end aligns with parent end
///   // ↑ same as centering in both axes with bias = 0.5
/// )
/// ```
class ConstraintData {
  const ConstraintData({
    // ── Horizontal physical ──────────────────────────────────────────────────
    this.leftToLeft,
    this.leftToRight,
    this.rightToLeft,
    this.rightToRight,
    // ── Horizontal directional (preferred, RTL-aware) ────────────────────────
    this.startToStart,
    this.startToEnd,
    this.endToStart,
    this.endToEnd,
    // ── Vertical ─────────────────────────────────────────────────────────────
    this.topToTop,
    this.topToBottom,
    this.bottomToTop,
    this.bottomToBottom,
    // ── Margins ──────────────────────────────────────────────────────────────
    this.marginLeft = 0,
    this.marginRight = 0,
    this.marginStart = 0,
    this.marginEnd = 0,
    this.marginTop = 0,
    this.marginBottom = 0,
    // ── Bias (0.0 = toward start/top, 1.0 = toward end/bottom) ───────────────
    this.horizontalBias = 0.5,
    this.verticalBias = 0.5,
    // ── Sizing ───────────────────────────────────────────────────────────────
    this.width = ConstraintDimension.wrapContent,
    this.height = ConstraintDimension.wrapContent,
    // ── Aspect ratio (width / height) ────────────────────────────────────────
    this.aspectRatio,
    // ── Z-order override ─────────────────────────────────────────────────────
    this.zIndex,
    // ── Visibility ───────────────────────────────────────────────────────────
    this.gone = false,
    // ── Guideline config (internal — set via [Guideline] widget) ─────────────
    this.guidelineConfig,
  });

  // ── Horizontal constraints ────────────────────────────────────────────────

  /// My left edge aligns with [leftToLeft]'s left edge.
  final ConstraintId? leftToLeft;

  /// My left edge aligns with [leftToRight]'s right edge (I am to its right).
  final ConstraintId? leftToRight;

  /// My right edge aligns with [rightToLeft]'s left edge (I am to its left).
  final ConstraintId? rightToLeft;

  /// My right edge aligns with [rightToRight]'s right edge.
  final ConstraintId? rightToRight;

  /// RTL-aware: my start edge aligns with [startToStart]'s start edge.
  final ConstraintId? startToStart;

  /// RTL-aware: my start edge aligns with [startToEnd]'s end edge.
  final ConstraintId? startToEnd;

  /// RTL-aware: my end edge aligns with [endToStart]'s start edge.
  final ConstraintId? endToStart;

  /// RTL-aware: my end edge aligns with [endToEnd]'s end edge.
  final ConstraintId? endToEnd;

  // ── Vertical constraints ──────────────────────────────────────────────────

  /// My top edge aligns with [topToTop]'s top edge.
  final ConstraintId? topToTop;

  /// My top edge aligns with [topToBottom]'s bottom edge (I am below it).
  final ConstraintId? topToBottom;

  /// My bottom edge aligns with [bottomToTop]'s top edge (I am above it).
  final ConstraintId? bottomToTop;

  /// My bottom edge aligns with [bottomToBottom]'s bottom edge.
  final ConstraintId? bottomToBottom;

  // ── Margins ───────────────────────────────────────────────────────────────

  final double marginLeft;
  final double marginRight;

  /// Overrides [marginLeft] when set (RTL-aware).
  final double marginStart;

  /// Overrides [marginRight] when set (RTL-aware).
  final double marginEnd;

  final double marginTop;
  final double marginBottom;

  // ── Bias ──────────────────────────────────────────────────────────────────

  /// Position within available horizontal space: 0.0 = start, 0.5 = center,
  /// 1.0 = end. Only applies when constrained on both horizontal sides.
  final double horizontalBias;

  /// Position within available vertical space: 0.0 = top, 0.5 = center,
  /// 1.0 = bottom. Only applies when constrained on both vertical sides.
  final double verticalBias;

  // ── Sizing ────────────────────────────────────────────────────────────────

  final ConstraintDimension width;
  final ConstraintDimension height;

  /// Aspect ratio enforced as `width / height`.
  /// If [width] is known, [height] = width / ratio.
  /// If [height] is known, [width] = height * ratio.
  final double? aspectRatio;

  // ── Misc ──────────────────────────────────────────────────────────────────

  /// Overrides z-paint order. Higher values paint on top. Defaults to child
  /// insertion order.
  final int? zIndex;

  /// When true the widget takes no space and is invisible. Constraints from
  /// other widgets to this widget resolve as if size is 0×0 at position (0,0).
  final bool gone;

  /// Internal: set by [Guideline] to indicate special positioning semantics.
  final GuidelineConfig? guidelineConfig;

  // ── Resolved accessors ────────────────────────────────────────────────────
  // startToX takes priority over leftToX for LTR. This matches Android's
  // behavior where start/end trump left/right.

  ConstraintId? get resolvedStartAnchor => startToStart ?? leftToLeft;
  ConstraintId? get resolvedStartToEndAnchor => startToEnd ?? leftToRight;
  ConstraintId? get resolvedEndToStartAnchor => endToStart ?? rightToLeft;
  ConstraintId? get resolvedEndAnchor => endToEnd ?? rightToRight;
  double get resolvedMarginStart => marginStart > 0 ? marginStart : marginLeft;
  double get resolvedMarginEnd => marginEnd > 0 ? marginEnd : marginRight;

  /// All sibling [ConstraintId]s referenced by this data (excludes [parent]).
  Set<ConstraintId> get siblingDependencies {
    final deps = <ConstraintId>{};
    void add(ConstraintId? id) {
      if (id != null && !id.isParent) deps.add(id);
    }

    add(resolvedStartAnchor);
    add(resolvedStartToEndAnchor);
    add(resolvedEndToStartAnchor);
    add(resolvedEndAnchor);
    add(topToTop);
    add(topToBottom);
    add(bottomToTop);
    add(bottomToBottom);
    return deps;
  }
}

/// Configuration for a Guideline helper widget.
class GuidelineConfig {
  const GuidelineConfig({
    required this.orientation,
    this.begin,
    this.end,
    this.fraction,
  }) : assert(
          (begin == null ? 0 : 1) +
                  (end == null ? 0 : 1) +
                  (fraction == null ? 0 : 1) ==
              1,
          'Exactly one of begin, end, or fraction must be set',
        );

  /// [Axis.vertical] = vertical line (positioned by x).
  /// [Axis.horizontal] = horizontal line (positioned by y).
  final Axis orientation;

  /// Fixed offset in logical pixels from the start/top edge.
  final double? begin;

  /// Fixed offset in logical pixels from the end/bottom edge.
  final double? end;

  /// Position as a fraction (0.0–1.0) of the parent dimension.
  final double? fraction;
}
