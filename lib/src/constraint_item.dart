import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'constraint_id.dart';
import 'constraint_layout_widget.dart';
import 'constraints.dart';
import 'dimension.dart';
import 'parent_data.dart';

/// Wraps a child widget with its constraint configuration for use inside
/// [ConstraintLayout].
///
/// ## Simple mode
/// ```dart
/// ConstraintItem(
///   id: cId('title'),
///   topToTop: parent,
///   startToStart: parent,
///   endToEnd: parent,
///   child: Text('Title'),
/// )
/// ```
///
/// ## Advanced mode (pass explicit [ConstraintData])
/// ```dart
/// ConstraintItem.data(
///   id: cId('title'),
///   data: ConstraintData(
///     topToTop: parent,
///     startToStart: parent,
///     endToEnd: parent,
///     width: ConstraintDimension.matchConstraint,
///     horizontalBias: 0.3,
///   ),
///   child: Text('Title'),
/// )
/// ```
class ConstraintItem extends ParentDataWidget<ConstraintParentData> {
  /// Simple constructor — common properties are exposed directly to minimise
  /// boilerplate. Use [ConstraintItem.data] for the full surface area.
  const ConstraintItem({
    required this.id,
    required super.child,
    super.key,
    // Horizontal
    this.leftToLeft,
    this.leftToRight,
    this.rightToLeft,
    this.rightToRight,
    this.startToStart,
    this.startToEnd,
    this.endToStart,
    this.endToEnd,
    // Vertical
    this.topToTop,
    this.topToBottom,
    this.bottomToTop,
    this.bottomToBottom,
    // Margins
    this.marginLeft = 0,
    this.marginRight = 0,
    this.marginStart = 0,
    this.marginEnd = 0,
    this.marginTop = 0,
    this.marginBottom = 0,
    // Bias
    this.horizontalBias = 0.5,
    this.verticalBias = 0.5,
    // Size
    this.width = ConstraintDimension.wrapContent,
    this.height = ConstraintDimension.wrapContent,
    this.aspectRatio,
    this.zIndex,
    this.gone = false,
  }) : _data = null;

  /// Advanced constructor — accepts a pre-built [ConstraintData] object.
  const ConstraintItem.data({
    required this.id,
    required ConstraintData data,
    required super.child,
    super.key,
  })  : _data = data,
        leftToLeft = null,
        leftToRight = null,
        rightToLeft = null,
        rightToRight = null,
        startToStart = null,
        startToEnd = null,
        endToStart = null,
        endToEnd = null,
        topToTop = null,
        topToBottom = null,
        bottomToTop = null,
        bottomToBottom = null,
        marginLeft = 0,
        marginRight = 0,
        marginStart = 0,
        marginEnd = 0,
        marginTop = 0,
        marginBottom = 0,
        horizontalBias = 0.5,
        verticalBias = 0.5,
        width = ConstraintDimension.wrapContent,
        height = ConstraintDimension.wrapContent,
        aspectRatio = null,
        zIndex = null,
        gone = false;

  final ConstraintId id;
  final ConstraintData? _data;

  // ── Horizontal ────────────────────────────────────────────────────────────
  final ConstraintId? leftToLeft;
  final ConstraintId? leftToRight;
  final ConstraintId? rightToLeft;
  final ConstraintId? rightToRight;
  final ConstraintId? startToStart;
  final ConstraintId? startToEnd;
  final ConstraintId? endToStart;
  final ConstraintId? endToEnd;

  // ── Vertical ─────────────────────────────────────────────────────────────
  final ConstraintId? topToTop;
  final ConstraintId? topToBottom;
  final ConstraintId? bottomToTop;
  final ConstraintId? bottomToBottom;

  // ── Margins ───────────────────────────────────────────────────────────────
  final double marginLeft;
  final double marginRight;
  final double marginStart;
  final double marginEnd;
  final double marginTop;
  final double marginBottom;

  // ── Bias ──────────────────────────────────────────────────────────────────
  final double horizontalBias;
  final double verticalBias;

  // ── Size ──────────────────────────────────────────────────────────────────
  final ConstraintDimension width;
  final ConstraintDimension height;
  final double? aspectRatio;
  final int? zIndex;
  final bool gone;

  ConstraintData get _effectiveData =>
      _data ??
      ConstraintData(
        leftToLeft: leftToLeft,
        leftToRight: leftToRight,
        rightToLeft: rightToLeft,
        rightToRight: rightToRight,
        startToStart: startToStart,
        startToEnd: startToEnd,
        endToStart: endToStart,
        endToEnd: endToEnd,
        topToTop: topToTop,
        topToBottom: topToBottom,
        bottomToTop: bottomToTop,
        bottomToBottom: bottomToBottom,
        marginLeft: marginLeft,
        marginRight: marginRight,
        marginStart: marginStart,
        marginEnd: marginEnd,
        marginTop: marginTop,
        marginBottom: marginBottom,
        horizontalBias: horizontalBias,
        verticalBias: verticalBias,
        width: width,
        height: height,
        aspectRatio: aspectRatio,
        zIndex: zIndex,
        gone: gone,
      );

  @override
  void applyParentData(RenderObject renderObject) {
    final pd = renderObject.parentData! as ConstraintParentData;
    bool needsLayout = false;

    if (pd.id != id) {
      pd.id = id;
      needsLayout = true;
    }

    final data = _effectiveData;
    if (pd.constraintData != data) {
      pd.constraintData = data;
      needsLayout = true;
    }

    if (needsLayout) {
      final targetParent = renderObject.parent;
      if (targetParent is RenderObject) {
        targetParent.markNeedsLayout();
      }
    }
  }

  @override
  Type get debugTypicalAncestorWidgetClass => ConstraintLayout;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<ConstraintId>('id', id));
  }
}
