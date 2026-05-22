import 'package:flutter/rendering.dart';

import 'constraint_id.dart';
import 'constraints.dart';

/// Stores constraint configuration and resolved layout results for each child
/// of a [ConstraintLayout].
class ConstraintParentData extends ContainerBoxParentData<RenderBox> {
  ConstraintId? id;
  ConstraintData? constraintData;

  // ── Resolved during performLayout ────────────────────────────────────────

  double resolvedLeft = 0;
  double resolvedTop = 0;
  double resolvedWidth = 0;
  double resolvedHeight = 0;

  /// True when this widget has been processed by [gone] = true.
  bool isGone = false;

  double get resolvedRight => resolvedLeft + resolvedWidth;
  double get resolvedBottom => resolvedTop + resolvedHeight;

  @override
  String toString() =>
      'ConstraintParentData(id: $id, '
      'rect: [$resolvedLeft, $resolvedTop, $resolvedRight, $resolvedBottom])';
}
