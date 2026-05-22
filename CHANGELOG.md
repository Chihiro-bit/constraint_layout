## 1.0.0

- Initial release.
- `ConstraintLayout` widget backed by a custom `RenderBox` with topological dependency resolution.
- `ConstraintItem` — wraps a child with full constraint configuration (start/end/top/bottom anchors, margins, bias, width/height mode, aspectRatio, zIndex, gone).
- `Guideline` — zero-size horizontal or vertical anchor positioned by fraction, begin, or end offset.
- `chainItems()` helper — builds spread, spreadInside, and packed chains without bi-directional dependencies.
- `ConstraintDimension` — `wrapContent`, `matchParent`, `matchConstraint`, `fixed(dp)`.
- Automatic wrap-content height when placed inside `SingleChildScrollView`.
- `debugShowIds` overlay for visualising constraint IDs during development.
- Circular dependency and unknown-ID errors reported as `FlutterError` (visible in both debug and release builds).
