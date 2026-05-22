import 'package:flutter/widgets.dart';

import 'constraint_id.dart';
import 'constraints.dart';
import 'constraint_item.dart';
import 'dimension.dart';

/// How a [ConstraintChain]'s children are distributed along the chain axis.
enum ChainStyle {
  /// Children spaced with equal gaps (including before first and after last).
  spread,

  /// Children spaced with equal gaps between them (no gap at outer edges).
  spreadInside,

  /// Children packed together; the group position is controlled by [bias].
  packed,
}

/// Arranges a list of widgets in a horizontal or vertical chain inside a
/// [ConstraintLayout], similar to Android's chain constraint.
///
/// A [ConstraintChain] expands into a series of [ConstraintItem] widgets and
/// handles spacing/bias calculations internally.
///
/// ## Example — horizontal spread chain
/// ```dart
/// ConstraintChain(
///   axis: Axis.horizontal,
///   style: ChainStyle.spread,
///   startAnchor: parent,
///   endAnchor: parent,
///   topAnchor: parent,   // all children share this top anchor
///   ids: [cId('a'), cId('b'), cId('c')],
///   children: [
///     Text('A'), Text('B'), Text('C'),
///   ],
/// )
/// ```
///
/// ## Implementation note
/// This is a **helper that generates [ConstraintItem]s** rather than a
/// custom render primitive. It computes appropriate constraints for each child
/// based on the chain style and returns a [Fragment] of [ConstraintItem]s.
///
/// For Phase-3 work, a native chain could be implemented directly in
/// [RenderConstraintLayout] for more precise control over stretch weighting.
class ConstraintChain extends StatelessWidget {
  const ConstraintChain({
    required this.axis,
    required this.ids,
    required this.children,
    this.style = ChainStyle.spread,
    this.startAnchor,
    this.endAnchor,
    this.topAnchor,
    this.bottomAnchor,
    this.bias = 0.5,
    this.itemMargin = 0,
    this.widthMode = ConstraintDimension.wrapContent,
    this.heightMode = ConstraintDimension.wrapContent,
    super.key,
  }) : assert(ids.length == children.length,
            'ConstraintChain: ids and children must have the same length.');

  final Axis axis;
  final List<ConstraintId> ids;
  final List<Widget> children;
  final ChainStyle style;

  /// The id the chain's first element is anchored to (start of chain).
  final ConstraintId? startAnchor;

  /// The id the chain's last element is anchored to (end of chain).
  final ConstraintId? endAnchor;

  /// Vertical anchor for horizontal chains (all items share this).
  final ConstraintId? topAnchor;
  final ConstraintId? bottomAnchor;

  /// Horizontal anchor for vertical chains (all items share this).
  // (reuse startAnchor/endAnchor for horizontal too)

  /// Bias when [style] is [ChainStyle.packed] (0.0–1.0).
  final double bias;

  /// Outer margin between consecutive items.
  final double itemMargin;

  final ConstraintDimension widthMode;
  final ConstraintDimension heightMode;

  /// Note: [ConstraintChain] cannot be used as a direct child of a widget tree.
  /// Use [chainItems] and spread the result into [ConstraintLayout.children].
  @override
  Widget build(BuildContext context) {
    assert(false,
        'ConstraintChain cannot be used as a standalone widget. '
        'Use chainItems(...) and spread its result into ConstraintLayout.children.');
    return const SizedBox.shrink();
  }
}


/// Convenience: expand a [ConstraintChain] into its [ConstraintItem] list for
/// use directly in [ConstraintLayout.children].
///
/// ```dart
/// ConstraintLayout(
///   children: [
///     ...chainItems(
///       axis: Axis.horizontal,
///       ids: [cId('a'), cId('b')],
///       children: [Text('A'), Text('B')],
///       startAnchor: parent,
///       endAnchor: parent,
///       topAnchor: parent,
///     ),
///   ],
/// )
/// ```
/// Generates a list of [ConstraintItem]s that form a chain.
///
/// ## Cycle-free implementation
/// Android's native chain uses bi-directional constraints (A.end→B.start AND
/// B.start→A.end) which would form a cycle in a dependency graph.  This
/// implementation uses bias-based positioning instead of back-references so
/// the topological sort in [RenderConstraintLayout] always succeeds.
///
/// ### Layout behaviour
/// - **spread**: each item is positioned independently with bias = (2i+1)/(2n).
///   Works best for equal-sized items.
/// - **spreadInside**: bias = i/(n-1); first item at start, last at end.
/// - **packed**: items chain forward (each after the previous); the first item
///   is centred with [bias], pulling the group with it.
List<Widget> chainItems({
  required Axis axis,
  required List<ConstraintId> ids,
  required List<Widget> children,
  ChainStyle style = ChainStyle.spread,
  ConstraintId? startAnchor,
  ConstraintId? endAnchor,
  ConstraintId? topAnchor,
  ConstraintId? bottomAnchor,
  double bias = 0.5,
  double itemMargin = 0,
  ConstraintDimension widthMode = ConstraintDimension.wrapContent,
  ConstraintDimension heightMode = ConstraintDimension.wrapContent,
}) {
  assert(ids.length == children.length);
  final n = ids.length;
  final result = <Widget>[];

  for (int i = 0; i < n; i++) {
    final id = ids[i];
    final isFirst = i == 0;

    ConstraintData data;

    if (axis == Axis.horizontal) {
      switch (style) {
        case ChainStyle.spread:
          // Each item positioned independently — no inter-item dependencies.
          // bias(i) = (2i+1)/(2n): 1/6, 3/6, 5/6 for n=3
          data = ConstraintData(
            startToStart: startAnchor,
            endToEnd: endAnchor,
            topToTop: topAnchor,
            bottomToBottom: bottomAnchor,
            horizontalBias: n > 1 ? (2 * i + 1) / (2 * n) : 0.5,
            width: widthMode,
            height: heightMode,
          );
        case ChainStyle.spreadInside:
          // First at start (bias=0), last at end (bias=1), rest interpolated.
          data = ConstraintData(
            startToStart: startAnchor,
            endToEnd: endAnchor,
            topToTop: topAnchor,
            bottomToBottom: bottomAnchor,
            horizontalBias: n > 1 ? i / (n - 1.0) : 0.5,
            width: widthMode,
            height: heightMode,
          );
        case ChainStyle.packed:
          // Forward-only chain: item[i] starts right of item[i-1].
          // For n=1, both anchors are set so [bias] centres the single item.
          // For n>1, items pack forward from startAnchor with no gap — centering
          // the whole group by bias would require knowing total group width
          // (a two-pass layout), which is not supported in this single-pass engine.
          data = ConstraintData(
            startToStart: isFirst ? startAnchor : null,
            startToEnd: isFirst ? null : ids[i - 1],
            endToEnd: n == 1 ? endAnchor : null,
            topToTop: topAnchor,
            bottomToBottom: bottomAnchor,
            marginStart: isFirst ? 0 : itemMargin,
            horizontalBias: bias,
            width: widthMode,
            height: heightMode,
          );
      }
    } else {
      // Vertical chain
      switch (style) {
        case ChainStyle.spread:
          data = ConstraintData(
            topToTop: startAnchor ?? topAnchor,
            bottomToBottom: endAnchor ?? bottomAnchor,
            startToStart: startAnchor,
            endToEnd: endAnchor,
            verticalBias: n > 1 ? (2 * i + 1) / (2 * n) : 0.5,
            width: widthMode,
            height: heightMode,
          );
        case ChainStyle.spreadInside:
          data = ConstraintData(
            topToTop: startAnchor ?? topAnchor,
            bottomToBottom: endAnchor ?? bottomAnchor,
            startToStart: startAnchor,
            endToEnd: endAnchor,
            verticalBias: n > 1 ? i / (n - 1.0) : 0.5,
            width: widthMode,
            height: heightMode,
          );
        case ChainStyle.packed:
          // Same single-pass limitation as horizontal: n=1 can use bias;
          // n>1 packs forward from topAnchor.
          data = ConstraintData(
            topToTop: isFirst ? (startAnchor ?? topAnchor) : null,
            topToBottom: isFirst ? null : ids[i - 1],
            bottomToBottom: n == 1 ? (endAnchor ?? bottomAnchor) : null,
            startToStart: startAnchor,
            endToEnd: endAnchor,
            marginTop: isFirst ? 0 : itemMargin,
            verticalBias: bias,
            width: widthMode,
            height: heightMode,
          );
      }
    }

    result.add(ConstraintItem.data(
      id: id,
      data: data,
      child: children[i],
    ));
  }
  return result;
}
