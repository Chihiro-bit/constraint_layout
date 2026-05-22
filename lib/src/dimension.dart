/// How a widget's dimension is determined within a [ConstraintLayout].
enum ConstraintSizeMode {
  /// Widget measures itself (default). Equivalent to `wrap_content`.
  wrapContent,

  /// Widget fills the ConstraintLayout container. Equivalent to `match_parent`.
  matchParent,

  /// Width/height is determined by the spread between two constraint anchors.
  /// Equivalent to `0dp` in Android ConstraintLayout.
  matchConstraint,

  /// Explicit pixel size.
  fixed,
}

/// Specifies how a single dimension (width or height) should be computed.
class ConstraintDimension {
  const ConstraintDimension._({required this.mode, this.value});

  final ConstraintSizeMode mode;

  /// Pixel value when [mode] is [ConstraintSizeMode.fixed].
  final double? value;

  /// Widget determines its own size via intrinsic measurement.
  static const ConstraintDimension wrapContent =
      ConstraintDimension._(mode: ConstraintSizeMode.wrapContent);

  /// Widget fills available space in the ConstraintLayout.
  static const ConstraintDimension matchParent =
      ConstraintDimension._(mode: ConstraintSizeMode.matchParent);

  /// Size is determined by constraint edge spread (0dp equivalent).
  /// Requires constraints on both sides of the dimension.
  static const ConstraintDimension matchConstraint =
      ConstraintDimension._(mode: ConstraintSizeMode.matchConstraint);

  /// Fixed pixel size.
  const ConstraintDimension.fixed(double pixels)
      : this._(mode: ConstraintSizeMode.fixed, value: pixels);

  @override
  String toString() => switch (mode) {
        ConstraintSizeMode.wrapContent => 'wrapContent',
        ConstraintSizeMode.matchParent => 'matchParent',
        ConstraintSizeMode.matchConstraint => 'matchConstraint',
        ConstraintSizeMode.fixed => 'fixed($value)',
      };
}
