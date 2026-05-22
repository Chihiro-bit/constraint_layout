import 'package:flutter/widgets.dart';

import 'render_constraint_layout.dart';

/// A layout widget that positions its children using a constraint-based system
/// inspired by Android's `ConstraintLayout`.
///
/// ## Basic usage
/// ```dart
/// ConstraintLayout(
///   children: [
///     ConstraintItem(
///       id: cId('title'),
///       topToTop: parent, startToStart: parent, endToEnd: parent,
///       child: Text('Hello'),
///     ),
///     ConstraintItem(
///       id: cId('btn'),
///       topToBottom: cId('title'), marginTop: 16,
///       startToStart: parent, endToEnd: parent,
///       child: ElevatedButton(onPressed: () {}, child: Text('Go')),
///     ),
///   ],
/// )
/// ```
///
/// ## Scroll support
/// Wrap in [SingleChildScrollView] for vertically scrollable content.
/// The layout automatically infers wrap-content height when given unbounded
/// height constraints:
/// ```dart
/// SingleChildScrollView(
///   child: ConstraintLayout(
///     children: [...],
///   ),
/// )
/// ```
///
/// ## Implementation notes
/// Uses a fully custom [RenderBox] ([RenderConstraintLayout]) — not Stack or
/// Positioned — to correctly implement two-pass constraint solving with
/// topological ordering of dependencies.
class ConstraintLayout extends MultiChildRenderObjectWidget {
  const ConstraintLayout({
    super.key,
    super.children,
    this.debugShowIds = false,
  });

  /// When true, overlays each child's [ConstraintId] label for debugging.
  /// Only active in debug mode.
  final bool debugShowIds;

  @override
  RenderConstraintLayout createRenderObject(BuildContext context) {
    return RenderConstraintLayout(debugShowIds: debugShowIds);
  }

  @override
  void updateRenderObject(
      BuildContext context, RenderConstraintLayout renderObject) {
    renderObject.debugShowIds = debugShowIds;
  }

}
