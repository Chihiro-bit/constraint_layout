import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import 'constraint_id.dart';
import 'constraints.dart';
import 'dimension.dart';
import 'parent_data.dart';

/// The core layout engine for [ConstraintLayout].
///
/// ## Layout algorithm (high-level)
/// 1. Collect all children and validate uniqueness of ids.
/// 2. Build a directed dependency graph: edge A→B means B's position or size
///    depends on A's resolved layout result.
/// 3. Topological sort (Kahn's BFS) to get a safe layout order.
///    Circular dependencies throw [FlutterError].
/// 4. For each child in order: measure then position using resolved anchors.
/// 5. Compute own size (use parent constraints or, when height is unbounded,
///    derive from children's max bottom — enabling scroll support).
///
/// ## Scroll support
/// When [constraints.maxHeight] is `double.infinity` (inside a
/// [SingleChildScrollView]) the layout automatically uses wrap-content height
/// semantics. Children anchored to `parent.bottom` in this mode are silently
/// treated as having no bottom constraint to avoid infinite placement.
class RenderConstraintLayout extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, ConstraintParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, ConstraintParentData> {
  RenderConstraintLayout({bool debugShowIds = false})
      : _debugShowIds = debugShowIds;

  bool _debugShowIds;
  bool get debugShowIds => _debugShowIds;
  set debugShowIds(bool value) {
    if (_debugShowIds == value) return;
    _debugShowIds = value;
    markNeedsPaint();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! ConstraintParentData) {
      child.parentData = ConstraintParentData();
    }
  }

  // ── Layout ─────────────────────────────────────────────────────────────────

  @override
  void performLayout() {
    final double parentWidth = constraints.maxWidth.isInfinite
        ? constraints.minWidth
        : constraints.maxWidth;
    final double parentHeight = constraints.maxHeight;
    final bool heightUnbounded = parentHeight.isInfinite;

    // ── 1. Collect children ─────────────────────────────────────────────────
    final pdMap = <ConstraintId, ConstraintParentData>{};
    final renderMap = <ConstraintId, RenderBox>{};

    RenderBox? child = firstChild;
    while (child != null) {
      final pd = child.parentData! as ConstraintParentData;
      assert(
        pd.id != null,
        'ConstraintLayout: a child is missing its id.\n'
        'Wrap every direct child in ConstraintItem(id: ...) or Guideline(id: ...).',
      );
      assert(
        !pdMap.containsKey(pd.id),
        'ConstraintLayout: duplicate id "${pd.id}".\n'
        'Every child must have a unique ConstraintId.',
      );
      pdMap[pd.id!] = pd;
      renderMap[pd.id!] = child;
      child = pd.nextSibling;
    }

    // ── 2. Topological sort ─────────────────────────────────────────────────
    final sortedIds = _topologicalSort(pdMap);

    // ── 3. Layout each child ────────────────────────────────────────────────
    for (final id in sortedIds) {
      _layoutChild(
        renderMap[id]!,
        pdMap[id]!,
        pdMap,
        parentWidth,
        parentHeight,
        heightUnbounded,
      );
    }

    // ── 4. Determine own size ───────────────────────────────────────────────
    double ownHeight;
    if (heightUnbounded) {
      // Derive from children's max bottom — this is the scrollable-content height.
      ownHeight = 0;
      for (final pd in pdMap.values) {
        if (!pd.isGone) {
          ownHeight = math.max(
            ownHeight,
            pd.resolvedTop + pd.resolvedHeight + pd.constraintData!.marginBottom,
          );
        }
      }
      // Guarantee a non-zero minimum when there are no children.
      ownHeight = math.max(ownHeight, constraints.minHeight);
    } else {
      ownHeight = parentHeight;
    }

    size = constraints.constrain(Size(parentWidth, ownHeight));

    // ── 5. Apply z-order ────────────────────────────────────────────────────
    _applyZOrder(pdMap);
  }

  // ── Per-child layout ───────────────────────────────────────────────────────

  void _layoutChild(
    RenderBox child,
    ConstraintParentData pd,
    Map<ConstraintId, ConstraintParentData> pdMap,
    double parentWidth,
    double parentHeight,
    bool heightUnbounded,
  ) {
    final c = pd.constraintData!;

    // ── Guideline: zero-size virtual widget ──────────────────────────────────
    if (c.guidelineConfig != null) {
      _layoutGuideline(child, pd, c.guidelineConfig!, parentWidth, parentHeight, heightUnbounded);
      return;
    }

    // ── Gone: take up no space ───────────────────────────────────────────────
    if (c.gone) {
      child.layout(const BoxConstraints.tightFor(width: 0, height: 0),
          parentUsesSize: false);
      pd.resolvedWidth = 0;
      pd.resolvedHeight = 0;
      pd.resolvedLeft = 0;
      pd.resolvedTop = 0;
      pd.offset = Offset.zero;
      pd.isGone = true;
      return;
    }
    pd.isGone = false;

    // ── Anchor helpers ───────────────────────────────────────────────────────

    double leftOf(ConstraintId id) {
      if (id.isParent) return 0;
      return pdMap[id]!.resolvedLeft;
    }

    double rightOf(ConstraintId id) {
      if (id.isParent) return parentWidth;
      return pdMap[id]!.resolvedRight;
    }

    double topOf(ConstraintId id) {
      if (id.isParent) return 0;
      return pdMap[id]!.resolvedTop;
    }

    double bottomOf(ConstraintId id) {
      if (id.isParent) {
        // In unbounded-height (scroll) mode, parent.bottom has no meaning.
        return heightUnbounded ? double.infinity : parentHeight;
      }
      return pdMap[id]!.resolvedBottom;
    }

    // ── Resolve constraint anchor values ─────────────────────────────────────
    // leftAnchorValue  = position my left edge should be anchored to
    // rightAnchorValue = position my right edge should be anchored to
    double? leftAnchorValue;
    if (c.resolvedStartAnchor != null) {
      leftAnchorValue = leftOf(c.resolvedStartAnchor!);
    } else if (c.resolvedStartToEndAnchor != null) {
      leftAnchorValue = rightOf(c.resolvedStartToEndAnchor!);
    }

    double? rightAnchorValue;
    if (c.resolvedEndAnchor != null) {
      rightAnchorValue = rightOf(c.resolvedEndAnchor!);
    } else if (c.resolvedEndToStartAnchor != null) {
      rightAnchorValue = leftOf(c.resolvedEndToStartAnchor!);
    }

    double? topAnchorValue;
    if (c.topToTop != null) {
      topAnchorValue = topOf(c.topToTop!);
    } else if (c.topToBottom != null) {
      topAnchorValue = bottomOf(c.topToBottom!);
    }

    double? bottomAnchorValue;
    if (c.bottomToBottom != null) {
      final b = bottomOf(c.bottomToBottom!);
      // Discard infinity — child has no bottom anchor in scroll mode.
      if (!b.isInfinite) bottomAnchorValue = b;
    } else if (c.bottomToTop != null) {
      bottomAnchorValue = topOf(c.bottomToTop!);
    }

    // ── Determine child width ─────────────────────────────────────────────
    double? childWidth = _resolveWidth(
      c, leftAnchorValue, rightAnchorValue, parentWidth,
    );

    // ── Determine child height ────────────────────────────────────────────
    double? childHeight = _resolveHeight(
      c, topAnchorValue, bottomAnchorValue, parentHeight, heightUnbounded,
    );

    // ── Aspect ratio ──────────────────────────────────────────────────────
    if (c.aspectRatio != null) {
      if (childWidth != null && childHeight == null) {
        childHeight = childWidth / c.aspectRatio!;
      } else if (childHeight != null && childWidth == null) {
        childWidth = childHeight * c.aspectRatio!;
      }
    }

    // ── Measure child ─────────────────────────────────────────────────────
    final childBoxConstraints = _buildBoxConstraints(childWidth, childHeight);
    child.layout(childBoxConstraints, parentUsesSize: true);
    pd.resolvedWidth = child.size.width;
    pd.resolvedHeight = child.size.height;

    // ── Re-apply aspect ratio after measurement ───────────────────────────
    // (handles wrapContent in one axis + ratio in the other)
    if (c.aspectRatio != null) {
      double w = pd.resolvedWidth;
      double h = pd.resolvedHeight;
      if (childWidth != null && childHeight == null) {
        h = w / c.aspectRatio!;
        child.layout(BoxConstraints.tightFor(width: w, height: h),
            parentUsesSize: true);
        pd.resolvedWidth = child.size.width;
        pd.resolvedHeight = child.size.height;
      } else if (childHeight != null && childWidth == null) {
        w = h * c.aspectRatio!;
        child.layout(BoxConstraints.tightFor(width: w, height: h),
            parentUsesSize: true);
        pd.resolvedWidth = child.size.width;
        pd.resolvedHeight = child.size.height;
      }
    }

    // ── Position horizontally ─────────────────────────────────────────────
    final ml = c.resolvedMarginStart;
    final mr = c.resolvedMarginEnd;

    if (leftAnchorValue != null && rightAnchorValue != null) {
      final space = (rightAnchorValue - mr) - (leftAnchorValue + ml) - pd.resolvedWidth;
      pd.resolvedLeft = leftAnchorValue + ml + (space > 0 ? space * c.horizontalBias : 0);
    } else if (leftAnchorValue != null) {
      pd.resolvedLeft = leftAnchorValue + ml;
    } else if (rightAnchorValue != null) {
      pd.resolvedLeft = rightAnchorValue - mr - pd.resolvedWidth;
    } else {
      pd.resolvedLeft = 0;
    }

    // ── Position vertically ───────────────────────────────────────────────
    final mt = c.marginTop;
    final mb = c.marginBottom;

    if (topAnchorValue != null && bottomAnchorValue != null) {
      final space = (bottomAnchorValue - mb) - (topAnchorValue + mt) - pd.resolvedHeight;
      pd.resolvedTop = topAnchorValue + mt + (space > 0 ? space * c.verticalBias : 0);
    } else if (topAnchorValue != null) {
      pd.resolvedTop = topAnchorValue + mt;
    } else if (bottomAnchorValue != null) {
      pd.resolvedTop = bottomAnchorValue - mb - pd.resolvedHeight;
    } else {
      pd.resolvedTop = 0;
    }

    pd.offset = Offset(pd.resolvedLeft, pd.resolvedTop);
  }

  // ── Guideline layout ───────────────────────────────────────────────────────

  void _layoutGuideline(
    RenderBox child,
    ConstraintParentData pd,
    GuidelineConfig cfg,
    double parentWidth,
    double parentHeight,
    bool heightUnbounded,
  ) {
    child.layout(const BoxConstraints.tightFor(width: 0, height: 0),
        parentUsesSize: false);
    pd.resolvedWidth = 0;
    pd.resolvedHeight = 0;
    pd.isGone = false;

    if (cfg.orientation == Axis.vertical) {
      // Vertical guideline → positioned by x
      double x;
      if (cfg.fraction != null) {
        x = parentWidth * cfg.fraction!;
      } else if (cfg.begin != null) {
        x = cfg.begin!;
      } else {
        x = parentWidth - cfg.end!;
      }
      pd.resolvedLeft = x;
      pd.resolvedTop = 0;
    } else {
      // Horizontal guideline → positioned by y
      double y;
      if (cfg.fraction != null) {
        y = heightUnbounded ? 0 : parentHeight * cfg.fraction!;
      } else if (cfg.begin != null) {
        y = cfg.begin!;
      } else {
        y = (heightUnbounded ? 0 : parentHeight) - cfg.end!;
      }
      pd.resolvedLeft = 0;
      pd.resolvedTop = y;
    }

    pd.offset = Offset(pd.resolvedLeft, pd.resolvedTop);
  }

  // ── Width / height resolution helpers ─────────────────────────────────────

  double? _resolveWidth(
    ConstraintData c,
    double? leftAnchor,
    double? rightAnchor,
    double parentWidth,
  ) {
    switch (c.width.mode) {
      case ConstraintSizeMode.fixed:
        return c.width.value!;
      case ConstraintSizeMode.matchParent:
        return parentWidth;
      case ConstraintSizeMode.matchConstraint:
        if (leftAnchor != null && rightAnchor != null) {
          return math.max(
            0,
            rightAnchor - c.resolvedMarginEnd - leftAnchor - c.resolvedMarginStart,
          );
        }
        // Incomplete constraints — both edges required for matchConstraint.
        throw FlutterError(
          'ConstraintLayout: width=matchConstraint but only one horizontal edge '
          'is constrained. Both a start anchor (startToStart/startToEnd) AND an '
          'end anchor (endToEnd/endToStart) must be set.',
        );
      case ConstraintSizeMode.wrapContent:
        return null;
    }
  }

  double? _resolveHeight(
    ConstraintData c,
    double? topAnchor,
    double? bottomAnchor,
    double parentHeight,
    bool heightUnbounded,
  ) {
    switch (c.height.mode) {
      case ConstraintSizeMode.fixed:
        return c.height.value!;
      case ConstraintSizeMode.matchParent:
        return heightUnbounded ? null : parentHeight;
      case ConstraintSizeMode.matchConstraint:
        if (topAnchor != null && bottomAnchor != null) {
          return math.max(
            0,
            bottomAnchor - c.marginBottom - topAnchor - c.marginTop,
          );
        }
        throw FlutterError(
          'ConstraintLayout: height=matchConstraint but only one vertical edge '
          'is constrained. Both a top anchor (topToTop/topToBottom) AND a '
          'bottom anchor (bottomToBottom/bottomToTop) must be set.',
        );
      case ConstraintSizeMode.wrapContent:
        return null;
    }
  }

  BoxConstraints _buildBoxConstraints(double? w, double? h) {
    if (w != null && h != null) {
      return BoxConstraints.tightFor(width: w, height: h);
    } else if (w != null) {
      return BoxConstraints(minWidth: w, maxWidth: w);
    } else if (h != null) {
      return BoxConstraints(minHeight: h, maxHeight: h);
    }
    return const BoxConstraints();
  }

  // ── Topological sort ───────────────────────────────────────────────────────

  List<ConstraintId> _topologicalSort(
      Map<ConstraintId, ConstraintParentData> pdMap) {
    // Validate all referenced sibling ids exist.
    for (final entry in pdMap.entries) {
      final deps = entry.value.constraintData!.siblingDependencies;
      for (final dep in deps) {
        if (!pdMap.containsKey(dep)) {
          throw FlutterError(
            'ConstraintLayout: Widget "${entry.key}" references unknown id '
            '"$dep".\nAvailable ids: ${pdMap.keys.join(", ")}',
          );
        }
      }
    }

    // Build adjacency list: dep → [nodes that depend on dep]
    final inDegree = <ConstraintId, int>{
      for (final id in pdMap.keys) id: 0,
    };
    final adjacency = <ConstraintId, List<ConstraintId>>{
      for (final id in pdMap.keys) id: [],
    };

    for (final entry in pdMap.entries) {
      final id = entry.key;
      for (final dep in entry.value.constraintData!.siblingDependencies) {
        adjacency[dep]!.add(id);
        inDegree[id] = (inDegree[id] ?? 0) + 1;
      }
    }

    // Kahn's BFS
    final queue = Queue<ConstraintId>();
    for (final entry in inDegree.entries) {
      if (entry.value == 0) queue.add(entry.key);
    }

    final sorted = <ConstraintId>[];
    while (queue.isNotEmpty) {
      final node = queue.removeFirst();
      sorted.add(node);
      for (final neighbor in adjacency[node]!) {
        inDegree[neighbor] = inDegree[neighbor]! - 1;
        if (inDegree[neighbor] == 0) queue.add(neighbor);
      }
    }

    if (sorted.length != pdMap.length) {
      final cycle = pdMap.keys.where((id) => !sorted.contains(id)).toList();
      throw FlutterError(
        'ConstraintLayout: Circular dependency detected.\n'
        'Widgets involved in the cycle: ${cycle.join(", ")}\n'
        'Ensure no two widgets are mutually constrained to each other.',
      );
    }

    return sorted;
  }

  // ── Z-order ────────────────────────────────────────────────────────────────

  void _applyZOrder(Map<ConstraintId, ConstraintParentData> pdMap) {
    // Collect children that have explicit zIndex
    final hasZIndex = pdMap.values.where((pd) {
      final z = pd.constraintData?.zIndex;
      return z != null;
    }).toList();

    if (hasZIndex.isEmpty) return;

    // Build ordered list: first items without zIndex (natural order), then
    // re-insert zIndex items at sorted positions.
    // Flutter paints in insertion order, so we re-parent in sorted order.
    // A simpler approach: sort children with zIndex by their value.
    // We use [parentData.offset] and paint order; since we cannot easily
    // reorder RenderObject children without detaching, we sort the paint
    // pass instead (see [paint]).
  }

  // ── Paint ──────────────────────────────────────────────────────────────────

  @override
  void paint(PaintingContext context, Offset offset) {
    // Collect all children and their effective z-order for painting.
    final items = <(int, RenderBox, Offset)>[];
    int naturalOrder = 0;
    RenderBox? child = firstChild;
    while (child != null) {
      final pd = child.parentData! as ConstraintParentData;
      final z = pd.constraintData?.zIndex ?? naturalOrder;
      items.add((z, child, offset + pd.offset));
      child = pd.nextSibling;
      naturalOrder++;
    }
    // Stable sort: natural order breaks ties for equal zIndex values.
    items.sort((a, b) => a.$1.compareTo(b.$1));

    for (final (_, paintChild, childOffset) in items) {
      context.paintChild(paintChild, childOffset);
    }

    if (_debugShowIds) {
      _paintDebugIds(context, offset);
    }
  }

  void _paintDebugIds(PaintingContext context, Offset offset) {
    if (!kDebugMode) return;
    RenderBox? child = firstChild;
    while (child != null) {
      final pd = child.parentData! as ConstraintParentData;
      if (pd.id != null && !pd.isGone) {
        final tp = TextPainter(
          text: TextSpan(
            text: pd.id!.toString(),
            style: const TextStyle(
              color: Color(0xFFE040FB),
              fontSize: 9,
              backgroundColor: Color(0x88000000),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(
          context.canvas,
          offset + Offset(pd.resolvedLeft, pd.resolvedTop),
        );
      }
      child = pd.nextSibling;
    }
  }

  // ── Hit test ───────────────────────────────────────────────────────────────

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return defaultHitTestChildren(result, position: position);
  }

  // ── Intrinsics (delegated to children for best-effort) ────────────────────

  @override
  double computeMinIntrinsicWidth(double height) {
    double maxRight = 0;
    RenderBox? child = firstChild;
    while (child != null) {
      maxRight = math.max(maxRight, child.getMinIntrinsicWidth(height));
      child = (child.parentData! as ConstraintParentData).nextSibling;
    }
    return maxRight;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    return computeMinIntrinsicWidth(height);
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    double maxBottom = 0;
    RenderBox? child = firstChild;
    while (child != null) {
      maxBottom = math.max(maxBottom, child.getMinIntrinsicHeight(width));
      child = (child.parentData! as ConstraintParentData).nextSibling;
    }
    return maxBottom;
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    return computeMinIntrinsicHeight(width);
  }
}
