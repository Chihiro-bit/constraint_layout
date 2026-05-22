import 'package:flutter/widgets.dart';

import 'constraint_id.dart';
import 'constraints.dart';
import 'constraint_item.dart';

/// A zero-size virtual widget that acts as an anchor for other children inside
/// a [ConstraintLayout].
///
/// A guideline is invisible and has no size. Other children reference it by
/// [id] and constrain to its edges.
///
/// ## Examples
///
/// ### Vertical guideline at 40% from start
/// ```dart
/// Guideline(
///   id: cId('vGuide'),
///   orientation: Axis.vertical,
///   fraction: 0.4,
/// ),
/// ConstraintItem(
///   id: cId('label'),
///   startToEnd: cId('vGuide'),   // label starts at 40% mark
///   topToTop: parent,
///   child: Text('Value'),
/// ),
/// ```
///
/// ### Horizontal guideline at 200px from top
/// ```dart
/// Guideline(
///   id: cId('hGuide'),
///   orientation: Axis.horizontal,
///   begin: 200,
/// ),
/// ConstraintItem(
///   id: cId('footer'),
///   topToBottom: cId('hGuide'),  // footer starts at y=200
///   startToStart: parent, endToEnd: parent,
///   child: Text('Footer'),
/// ),
/// ```
class Guideline extends StatelessWidget {
  const Guideline({
    required this.id,
    this.orientation = Axis.vertical,
    this.begin,
    this.end,
    this.fraction,
    super.key,
  }) : assert(
          (begin != null ? 1 : 0) + (end != null ? 1 : 0) + (fraction != null ? 1 : 0) == 1,
          'Guideline: exactly one of begin, end, or fraction must be set.',
        );

  final ConstraintId id;

  /// [Axis.vertical] creates a vertical line (positioned by x coordinate).
  /// [Axis.horizontal] creates a horizontal line (positioned by y coordinate).
  final Axis orientation;

  /// Fixed offset in logical pixels from the start (left or top) edge.
  final double? begin;

  /// Fixed offset in logical pixels from the end (right or bottom) edge.
  final double? end;

  /// Position as a fraction of the parent dimension (0.0–1.0).
  final double? fraction;

  @override
  Widget build(BuildContext context) {
    return ConstraintItem.data(
      id: id,
      data: ConstraintData(
        guidelineConfig: GuidelineConfig(
          orientation: orientation,
          begin: begin,
          end: end,
          fraction: fraction,
        ),
      ),
      child: const SizedBox.shrink(),
    );
  }
}
