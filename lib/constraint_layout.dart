/// Flutter ConstraintLayout — a constraint-based layout engine that mirrors
/// the developer experience of Android's `ConstraintLayout`.
///
/// ## Public API surface
/// - [ConstraintLayout] — the container widget
/// - [ConstraintItem] — wraps each child with its constraint data
/// - [ConstraintId] / [cId] / [parent] — type-safe widget identifiers
/// - [ConstraintData] — full constraint configuration object
/// - [ConstraintDimension] — size mode constants
/// - [Guideline] — zero-size anchor helper
/// - [chainItems] — helper to build constraint chains
/// - [ChainStyle] — chain distribution modes
library;

export 'src/chain.dart' show ChainStyle, chainItems;
export 'src/constraint_id.dart' show ConstraintId, cId, parent;
export 'src/constraint_item.dart' show ConstraintItem;
export 'src/constraint_layout_widget.dart' show ConstraintLayout;
export 'src/constraints.dart' show ConstraintData, GuidelineConfig;
export 'src/dimension.dart' show ConstraintDimension, ConstraintSizeMode;
export 'src/guideline.dart' show Guideline;
