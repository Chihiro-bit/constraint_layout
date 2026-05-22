import 'package:flutter/foundation.dart';

/// Type-safe identifier for widgets within a [ConstraintLayout].
///
/// Define ids as top-level or static constants to avoid string typos:
/// ```dart
/// const _title = ConstraintId('title');
/// const _subtitle = ConstraintId('subtitle');
/// ```
@immutable
class ConstraintId {
  const ConstraintId(String id)
      : assert(id != _kParentId, 'ConstraintId: "\$parent\$\$" is reserved'),
        _id = id;

  const ConstraintId._reserved(this._id);

  final String _id;

  static const String _kParentId = r'$$parent$$';

  /// References the [ConstraintLayout] container itself.
  static const ConstraintId parent = ConstraintId._reserved(_kParentId);

  bool get isParent => _id == _kParentId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is ConstraintId && other._id == _id);

  @override
  int get hashCode => _id.hashCode;

  @override
  String toString() => isParent ? 'parent' : 'id("$_id")';
}

/// Shorthand constructor for [ConstraintId].
ConstraintId cId(String id) => ConstraintId(id);

/// The [ConstraintLayout] container reference, equivalent to [ConstraintId.parent].
const ConstraintId parent = ConstraintId.parent;
