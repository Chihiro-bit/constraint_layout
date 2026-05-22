# Flutter ConstraintLayout

A Flutter layout widget that brings Android's `ConstraintLayout` experience to Flutter.
Position children relative to the parent or to each other using named constraint anchors,
without nesting `Column`, `Row`, `Stack`, and `Positioned` widgets.

## Features

- **Anchor-based positioning** — attach any edge of a widget to any edge of its parent or a sibling
- **Guidelines** — invisible zero-size anchors positioned by fraction or fixed offset
- **Chains** — distribute groups of widgets with `spread`, `spreadInside`, or `packed` styles
- **matchConstraint sizing** — a widget fills the gap between two anchors automatically
- **Bias** — fine-tune position between two opposing anchors (0.0 = start, 1.0 = end)
- **Aspect ratio** — derive one dimension from the other
- **zIndex** — control paint order independently from layout order
- **gone** — collapse a widget to zero size while keeping sibling offsets intact
- **Scroll support** — wrap in `SingleChildScrollView`; height adapts to content automatically
- **`debugShowIds` overlay** — visualise constraint IDs while developing

## Installation

```yaml
dependencies:
  constraint_layout: ^1.0.0
```

## Quick start

```dart
import 'package:constraint_layout/constraint_layout.dart';

const _title = ConstraintId('title');
const _btn   = ConstraintId('btn');

ConstraintLayout(
  children: [
    ConstraintItem(
      id: _title,
      topToTop: parent,
      startToStart: parent,
      endToEnd: parent,
      marginTop: 32,
      child: const Text('Hello, ConstraintLayout!'),
    ),
    ConstraintItem(
      id: _btn,
      topToBottom: _title,
      startToStart: parent,
      endToEnd: parent,
      marginTop: 16,
      child: ElevatedButton(onPressed: () {}, child: const Text('Go')),
    ),
  ],
)
```

## Core concepts

### ConstraintId

Each child needs a unique `ConstraintId`. Use the constructor directly or the `cId()` shorthand.
The pre-defined `parent` id refers to the `ConstraintLayout` itself.

```dart
const _box = ConstraintId('box');  // declare at file/class scope
final box2 = cId('box2');          // shorthand
```

`ConstraintId` has value equality: `ConstraintId('x') == ConstraintId('x')`.

### ConstraintItem

`ConstraintItem` is a `ParentDataWidget` that attaches constraint metadata to its child.

| Property | Description |
|---|---|
| `topToTop` / `topToBottom` | Align this widget's top edge to another's top or bottom |
| `bottomToTop` / `bottomToBottom` | Align this widget's bottom edge |
| `startToStart` / `startToEnd` | Align this widget's start (leading) edge |
| `endToStart` / `endToEnd` | Align this widget's end (trailing) edge |
| `leftToLeft` / `leftToRight` / `rightToLeft` / `rightToRight` | Absolute (LTR-only) equivalents |
| `marginTop/Bottom/Start/End/Left/Right` | Pixel offset applied after anchor resolution |
| `horizontalBias` / `verticalBias` | 0.0–1.0; distributes slack between opposing anchors |
| `width` / `height` | `ConstraintDimension` — see below |
| `aspectRatio` | Derive one dimension from the other (w/h ratio) |
| `zIndex` | Higher values paint on top; defaults to declaration order |
| `gone` | Collapses to 0×0; siblings treat its size as zero |

### ConstraintDimension

```dart
ConstraintDimension.wrapContent      // default — size to child (unconstrained)
ConstraintDimension.matchParent      // fill the ConstraintLayout
ConstraintDimension.matchConstraint  // fill between two opposing anchors
ConstraintDimension.fixed(120)       // exact logical pixels
```

`matchConstraint` requires **both** a start anchor and an end anchor (or top+bottom for height).
Omitting one throws a `FlutterError` in all build modes.

### Guideline

A zero-size helper widget that acts as an anchor target.

```dart
// Vertical guideline at 30% from the start
Guideline(id: _vg, orientation: Axis.vertical, fraction: 0.30),

// Horizontal guideline 80 px from the top
Guideline(id: _hg, orientation: Axis.horizontal, begin: 80),

// Horizontal guideline 40 px from the bottom
Guideline(id: _hg2, orientation: Axis.horizontal, end: 40),
```

Exactly one of `fraction`, `begin`, or `end` must be provided.

### Chains

`chainItems()` generates a list of `ConstraintItem`s that form a chain.
Spread the result directly into `ConstraintLayout.children`.

```dart
const _a = ConstraintId('a');
const _b = ConstraintId('b');
const _c = ConstraintId('c');

ConstraintLayout(
  children: [
    ...chainItems(
      axis: Axis.horizontal,
      style: ChainStyle.spread,
      ids: [_a, _b, _c],
      startAnchor: parent,
      endAnchor: parent,
      topAnchor: parent,
      children: [
        Text('A'), Text('B'), Text('C'),
      ],
    ),
  ],
)
```

| Style | Behaviour |
|---|---|
| `ChainStyle.spread` | Equal gaps including before first and after last item |
| `ChainStyle.spreadInside` | Equal gaps between items; no outer gaps |
| `ChainStyle.packed` | Items consecutive from `startAnchor`; use `bias` to shift the group |

Use `itemMargin` to add space between consecutive packed items.

### Scroll support

```dart
SingleChildScrollView(
  child: ConstraintLayout(
    children: [
      // Do NOT use bottomToBottom: parent here — height is unbounded
      ConstraintItem(
        id: _content,
        topToTop: parent,
        startToStart: parent,
        child: const SizedBox(height: 1200, width: 300),
      ),
    ],
  ),
)
```

When placed inside `SingleChildScrollView`, `ConstraintLayout` adopts wrap-content height
(the lowest child bottom edge). `matchParent` height and `bottomToBottom: parent` anchors
are silently treated as `wrapContent` / unconstrained in this mode.

## Recipes

### Center in parent

```dart
ConstraintItem(
  id: _box,
  topToTop: parent, bottomToBottom: parent,
  startToStart: parent, endToEnd: parent,
  child: const Text('Centered'),
)
```

### Sibling vertical alignment (same row)

```dart
// _label is already laid out; _value aligns its vertical center to _label's.
ConstraintItem(
  id: _value,
  topToTop: _label,
  bottomToBottom: _label,
  startToEnd: _label,
  marginStart: 8,
  child: const Text('42'),
)
```

### Fluid middle slot (fills remaining space)

```dart
// _left and _right are fixed-width; _middle fills the gap between them.
ConstraintItem(
  id: _middle,
  startToEnd: _left,
  endToStart: _right,
  topToTop: parent,
  bottomToBottom: parent,
  width: ConstraintDimension.matchConstraint,
  child: const TextField(),
)
```

### Overlapping badge (zIndex)

```dart
// Badge paints on top of the image.
ConstraintItem(
  id: _badge,
  topToTop: parent,
  endToEnd: parent,
  marginTop: 8, marginEnd: 8,
  zIndex: 10,
  child: const _DiscountBadge(),
)
```

## Known limitations

- **Packed chain group centering**: `ChainStyle.packed` with `n > 1` items packs forward from
  `startAnchor`. True group centering by `bias` is not supported because it would require a
  second layout pass to know the total group width.
- **RTL**: `start`/`end` anchors respect `Directionality`; `left`/`right` anchors are always
  absolute. Tested only with LTR.
- **No stretch chain weight**: Item weights (analogous to `layout_constraintHorizontal_weight`)
  are not implemented.
- **No barrier**: A barrier constraint that tracks the maximum edge of a group is not yet
  implemented.

## License

MIT — see [LICENSE](LICENSE).
