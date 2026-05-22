# Flutter ConstraintLayout — Usage Guide

A constraint-based layout engine for Flutter that mirrors the developer experience of Android's `ConstraintLayout`. Built on Flutter's native `RenderObject` system — not a Stack/Positioned hack.

---

## Table of Contents

1. [Overview](#1-overview)
2. [Installation](#2-installation)
3. [Quick Start](#3-quick-start)
4. [Core Concepts](#4-core-concepts)
5. [Horizontal Constraints](#5-horizontal-constraints)
6. [Vertical Constraints](#6-vertical-constraints)
7. [Margins](#7-margins)
8. [Bias](#8-bias)
9. [Size Modes](#9-size-modes)
10. [Aspect Ratio](#10-aspect-ratio)
11. [Z-Index](#11-z-index)
12. [Gone](#12-gone)
13. [Guideline](#13-guideline)
14. [Chains](#14-chains)
15. [Scroll Support](#15-scroll-support)
16. [Debug Tools](#16-debug-tools)
17. [Error Handling](#17-error-handling)
18. [Complete Examples](#18-complete-examples)
19. [API Reference](#19-api-reference)

---

## 1. Overview

Flutter's built-in layout widgets (Row, Column, Stack) handle many cases well, but expressing "widget A is centered between widget B's right edge and the parent's right edge" requires nesting and manual offset math. `ConstraintLayout` solves this by letting every child declare its position in terms of named anchor points on siblings or the parent — the same mental model Android developers already know.

**Why not Stack + Positioned?**

| | Stack + Positioned | ConstraintLayout |
|---|---|---|
| Sibling relationships | Manual math, fragile | Declarative, automatic |
| Dynamic sizes | Recalculate on every change | Reflows automatically |
| RTL support | Manual | Built-in (start/end) |
| Dependency ordering | You manage it | Topological sort |
| Circular dep detection | Silent wrong layout | FlutterError at runtime |

**Key differentiators**

- Uses `MultiChildRenderObjectWidget` + `RenderBox` — no composition overhead
- Topological sort ensures children are always laid out in the correct order
- Guideline helpers create invisible anchor lines at fractions or fixed offsets
- Chains distribute groups of widgets with configurable spacing styles
- Seamless scroll: wrap in `SingleChildScrollView` for auto wrap-content height

---

## 2. Installation

This package is local to your project. Add it to your `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  constraint_layout:
    path: ../constraint_layout   # adjust path as needed
```

Then import it:

```dart
import 'package:constraint_layout/constraint_layout.dart';
```

---

## 3. Quick Start

```dart
import 'package:flutter/material.dart';
import 'package:constraint_layout/constraint_layout.dart';

// 1. Declare type-safe IDs
const _title  = ConstraintId('title');
const _button = ConstraintId('button');

class MyPage extends StatelessWidget {
  const MyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ConstraintLayout(
        children: [
          // 2. Wrap every child in ConstraintItem
          ConstraintItem(
            id: _title,
            topToTop: parent,       // top edge → parent top
            startToStart: parent,   // start edge → parent start
            endToEnd: parent,       // end edge → parent end
            marginTop: 40,
            child: const Text('Hello, ConstraintLayout!',
                style: TextStyle(fontSize: 24)),
          ),

          ConstraintItem(
            id: _button,
            topToBottom: _title,    // top edge → title's bottom
            startToStart: parent,
            endToEnd: parent,
            marginTop: 24,
            child: ElevatedButton(
              onPressed: () {},
              child: const Text('Get Started'),
            ),
          ),
        ],
      ),
    );
  }
}
```

**Result:**

```
┌─────────────────────────┐
│   Hello, ConstraintLayout!  │  ← centered, 40px from top
│                         │
│        [Get Started]    │  ← centered, 24px below title
│                         │
└─────────────────────────┘
```

---

## 4. Core Concepts

### 4.1 ConstraintId

Every widget inside `ConstraintLayout` needs a unique identifier:

```dart
// Option 1: top-level const (preferred for compile-time safety)
const _myWidget = ConstraintId('myWidget');

// Option 2: cId() shorthand (identical, just terser)
final id = cId('myWidget');

// Option 3: inline (fine for one-off use)
ConstraintItem(id: ConstraintId('myWidget'), ...)
```

`ConstraintId` is an immutable value type — equality is based on the string name.

### 4.2 The `parent` sentinel

`parent` is a reserved `ConstraintId` that refers to the `ConstraintLayout` itself. Use it to constrain children to the layout's edges:

```dart
import 'package:constraint_layout/constraint_layout.dart';

// parent is a top-level const exported by the library
ConstraintItem(
  id: _myId,
  topToTop: parent,       // align my top with the layout's top
  endToEnd: parent,       // align my end with the layout's end
  child: ...,
)
```

### 4.3 ConstraintItem — the wrapper

Every direct child of `ConstraintLayout` must be a `ConstraintItem`. It is a `ParentDataWidget` — it does not add its own RenderObject; it simply attaches constraint metadata to the child.

```dart
// Simple constructor — pass constraints as named parameters
ConstraintItem(
  id: _myId,
  topToTop: parent,
  startToStart: parent,
  child: Text('Hello'),
)

// Data constructor — pass a pre-built ConstraintData object
ConstraintItem.data(
  id: _myId,
  data: ConstraintData(topToTop: parent, startToStart: parent),
  child: Text('Hello'),
)
```

### 4.4 Layout algorithm

1. **Collect** all children and validate ID uniqueness.
2. **Build dependency graph** — edge A→B means B depends on A's resolved position/size.
3. **Topological sort** (Kahn's BFS) — determines safe layout order; detects cycles.
4. **Measure + position** each child in sorted order.
5. **Compute own size** — either from parent constraints or from children's max-bottom (scroll mode).
6. **Paint** in zIndex order (insertion order for equal zIndex values).

---

## 5. Horizontal Constraints

Prefer the RTL-aware `start`/`end` family. Use `left`/`right` only when you always mean physical left/right regardless of text direction. If both are set, `start`/`end` takes priority.

### 5.1 Constraint fields

| Field | Meaning |
|---|---|
| `startToStart: X` | My **start** edge aligns with X's **start** edge |
| `startToEnd: X` | My **start** edge aligns with X's **end** edge (I am to the right of X) |
| `endToEnd: X` | My **end** edge aligns with X's **end** edge |
| `endToStart: X` | My **end** edge aligns with X's **start** edge (I am to the left of X) |
| `leftToLeft: X` | My **left** edge aligns with X's **left** edge |
| `leftToRight: X` | My **left** edge aligns with X's **right** edge |
| `rightToRight: X` | My **right** edge aligns with X's **right** edge |
| `rightToLeft: X` | My **right** edge aligns with X's **left** edge |

### 5.2 ASCII diagrams

**`startToStart: parent`** — flush to the left edge:
```
┌─── parent ───────────────────┐
│[A]                           │
└──────────────────────────────┘
 A.start == parent.start
```

**`endToEnd: parent`** — flush to the right edge:
```
┌─── parent ───────────────────┐
│                          [A] │
└──────────────────────────────┘
 A.end == parent.end
```

**`startToEnd: B`** — A is placed to the right of B:
```
┌─── parent ───────────────────┐
│ [B]  [A]                     │
└──────────────────────────────┘
 A.start == B.end
```

**Both `startToStart` + `endToEnd`** — horizontally centered (bias = 0.5):
```
┌─── parent ───────────────────┐
│          [  A  ]             │
└──────────────────────────────┘
 A.start→parent.start, A.end→parent.end → centered
```

### 5.3 Code examples

```dart
// Left-aligned
ConstraintItem(
  id: cId('left'),
  startToStart: parent,
  topToTop: parent,
  child: const Text('Left'),
)

// Right-aligned
ConstraintItem(
  id: cId('right'),
  endToEnd: parent,
  topToTop: parent,
  child: const Text('Right'),
)

// A is immediately to the right of B
ConstraintItem(
  id: cId('b'),
  startToEnd: cId('a'),
  topToTop: cId('a'),
  marginStart: 8,
  child: const Text('B'),
)

// A's right edge is 16px from parent's right edge
ConstraintItem(
  id: cId('badge'),
  endToEnd: parent,
  topToTop: parent,
  marginEnd: 16,
  marginTop: 16,
  child: const Icon(Icons.star),
)
```

---

## 6. Vertical Constraints

| Field | Meaning |
|---|---|
| `topToTop: X` | My **top** edge aligns with X's **top** edge |
| `topToBottom: X` | My **top** edge aligns with X's **bottom** edge (I am below X) |
| `bottomToBottom: X` | My **bottom** edge aligns with X's **bottom** edge |
| `bottomToTop: X` | My **bottom** edge aligns with X's **top** edge (I am above X) |

### 6.1 ASCII diagrams

**`topToBottom: A`** — B is placed below A:
```
┌─── parent ───────────────────┐
│ [      A      ]              │
│ [      B      ]              │  ← B.top == A.bottom
└──────────────────────────────┘
```

**`topToTop: A` + `bottomToBottom: A`** — B vertically centered within A's height:
```
┌─── parent ───────────────────┐
│ [   A (tall)              ]  │
│      [B]                     │  ← B.top→A.top, B.bottom→A.bottom → centered
└──────────────────────────────┘
```

### 6.2 Code examples

```dart
// B is 16px below A
ConstraintItem(
  id: cId('b'),
  topToBottom: cId('a'),
  marginTop: 16,
  startToStart: parent,
  child: const Text('B'),
)

// Rating label is vertically centered with the star row
ConstraintItem(
  id: cId('label'),
  topToTop: cId('stars'),
  bottomToBottom: cId('stars'),
  startToEnd: cId('stars'),
  marginStart: 8,
  child: const Text('4.5 (1.2k)'),
)

// Footer is 40px above parent's bottom
ConstraintItem(
  id: cId('footer'),
  bottomToBottom: parent,
  startToStart: parent,
  endToEnd: parent,
  marginBottom: 40,
  child: const Text('Footer'),
)
```

---

## 7. Margins

Margins push the widget away from its anchor. They only apply on the anchored side.

| Parameter | Applies to |
|---|---|
| `marginStart` | Left side of the widget (RTL-aware) |
| `marginEnd` | Right side of the widget (RTL-aware) |
| `marginLeft` | Physical left (used if marginStart == 0) |
| `marginRight` | Physical right (used if marginEnd == 0) |
| `marginTop` | Top side |
| `marginBottom` | Bottom side |

**Priority rule**: `marginStart`/`marginEnd` override `marginLeft`/`marginRight` when non-zero.

```dart
// 16px from parent's start, 24px from parent's top
ConstraintItem(
  id: _myId,
  startToStart: parent,
  topToTop: parent,
  marginStart: 16,
  marginTop: 24,
  child: ...,
)

// 12px gap between widget A and widget B (A is to the left of B)
ConstraintItem(
  id: cId('b'),
  startToEnd: cId('a'),
  marginStart: 12,
  topToTop: cId('a'),
  child: ...,
)
```

---

## 8. Bias

When a widget is constrained on **both** sides of an axis, bias controls how the remaining space is distributed:

```
bias = 0.0 → flush to start/top
bias = 0.5 → centered (default)
bias = 1.0 → flush to end/bottom
```

**Formula:**

```
resolvedLeft = leftAnchor + marginStart
             + max(0, availableSpace) × horizontalBias
```

where `availableSpace = rightAnchor − marginEnd − leftAnchor − marginStart − childWidth`.

### 8.1 Example — five dots at different biases

```dart
for (final (id, bias) in [
  (cId('dot0'),   0.00),
  (cId('dot25'),  0.25),
  (cId('dot50'),  0.50),
  (cId('dot75'),  0.75),
  (cId('dot100'), 1.00),
])
  ConstraintItem(
    id: id,
    startToStart: parent,
    endToEnd: parent,
    topToTop: parent,
    bottomToBottom: parent,
    horizontalBias: bias,
    child: const SizedBox(width: 12, height: 12, child: ...),
  ),
```

```
┌──────────────────────────────────────────────────┐
│●        ●         ●          ●                  ●│
│0.0     0.25      0.5        0.75               1.0│
└──────────────────────────────────────────────────┘
```

---

## 9. Size Modes

Set via `width:` and `height:` on `ConstraintItem`.

| Mode | Constant | Behavior |
|---|---|---|
| Wrap content | `ConstraintDimension.wrapContent` | Child measures itself (default) |
| Match parent | `ConstraintDimension.matchParent` | Fills the full parent dimension |
| Match constraint | `ConstraintDimension.matchConstraint` | Fills the space between the two anchors minus margins |
| Fixed | `ConstraintDimension.fixed(px)` | Exact pixel size |

### 9.1 wrapContent (default)

```dart
ConstraintItem(
  id: _id,
  startToStart: parent,
  topToTop: parent,
  // width and height default to wrapContent
  child: const Text('I size myself'),
)
```

### 9.2 matchParent

```dart
ConstraintItem(
  id: _id,
  topToTop: parent,
  startToStart: parent,
  width: ConstraintDimension.matchParent,   // full parent width
  height: ConstraintDimension.matchParent,  // full parent height
  child: Container(color: Colors.blue),
)
```

### 9.3 matchConstraint (0dp equivalent)

Requires **both** anchors on the same axis. The child fills exactly the space between the anchors minus margins.

```dart
// Full-width input field with 16px horizontal margins
ConstraintItem(
  id: _input,
  topToBottom: _title,
  startToStart: parent,
  endToEnd: parent,
  marginTop: 16,
  marginStart: 16,
  marginEnd: 16,
  width: ConstraintDimension.matchConstraint,
  child: const TextField(),
)
```

```
┌─── parent ───────────────────────┐
│ [         TextField         ]    │
│ ←16→                      ←16→  │
└──────────────────────────────────┘
```

### 9.4 fixed

```dart
ConstraintItem(
  id: _avatar,
  topToTop: parent,
  startToStart: parent,
  width: ConstraintDimension.fixed(64),
  height: ConstraintDimension.fixed(64),
  child: CircleAvatar(...),
)
```

---

## 10. Aspect Ratio

`aspectRatio` enforces a `width / height` ratio. Pair it with a fixed size on one axis:

```dart
// 16:9 thumbnail — width is determined by matchConstraint, height computed
ConstraintItem(
  id: _thumbnail,
  topToTop: parent,
  startToStart: parent,
  endToEnd: parent,
  width: ConstraintDimension.matchConstraint,
  aspectRatio: 16 / 9,   // height = width / (16/9)
  child: Image.network('...'),
)

// Square avatar — 80px wide, height computed from ratio 1:1
ConstraintItem(
  id: _avatar,
  topToTop: parent,
  startToStart: parent,
  width: ConstraintDimension.fixed(80),
  aspectRatio: 1.0,
  child: CircleAvatar(...),
)
```

---

## 11. Z-Index

By default, children paint in the order they appear in `children: [...]`. Use `zIndex` to override:

```dart
ConstraintLayout(
  children: [
    // Thumbnail — paints first (bottom layer)
    ConstraintItem(
      id: _thumbnail,
      topToTop: parent,
      startToStart: parent,
      endToEnd: parent,
      width: ConstraintDimension.matchConstraint,
      aspectRatio: 16 / 9,
      child: Container(color: Colors.grey),
    ),

    // Price badge — paints on top (zIndex: 10)
    ConstraintItem(
      id: _price,
      topToTop: _thumbnail,
      endToEnd: parent,
      marginTop: 12,
      marginEnd: 12,
      zIndex: 10,                // paint above everything else
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        color: Colors.red,
        child: const Text('\$299', style: TextStyle(color: Colors.white)),
      ),
    ),
  ],
)
```

**Rules:**
- Higher `zIndex` values paint on top.
- Widgets without `zIndex` use their natural insertion order as their effective z-value.
- For equal `zIndex` values, insertion order breaks ties (stable sort).

---

## 12. Gone

Setting `gone: true` makes a widget invisible and removes it from layout — it occupies 0×0 space at position (0, 0). Siblings that reference a gone widget resolve as if it has zero size at the origin.

```dart
ConstraintItem(
  id: _avatar,
  topToTop: parent,
  startToStart: parent,
  gone: true,               // invisible, no space, at (0, 0)
  child: CircleAvatar(...),
)

// This widget now starts at the parent's top (as if _avatar didn't exist)
ConstraintItem(
  id: _name,
  topToBottom: _avatar,     // resolves to y = 0 (avatar's gone-bottom)
  startToStart: parent,
  marginTop: 8,
  child: const Text('Jane Doe'),
)
```

**Difference from `Visibility(visible: false)`:**
`Visibility` keeps the widget in the layout tree (space is preserved). `gone: true` removes the widget from layout entirely.

---

## 13. Guideline

A `Guideline` is an invisible, zero-size anchor widget. Other children constrain to its edges. It is useful for splitting the layout into zones (e.g., a two-column form).

### 13.1 Vertical guideline (positioned by x)

```dart
Guideline(
  id: cId('vGuide'),
  orientation: Axis.vertical,
  fraction: 0.4,   // x = 40% of parent width
)

// Label fills the left column (parent.start → guideline)
ConstraintItem(
  id: cId('label'),
  startToStart: parent,
  endToEnd: cId('vGuide'),     // label ends at the guideline
  topToBottom: cId('prevRow'),
  marginTop: 16,
  child: const Text('Email'),
)

// Value fills the right column (guideline → parent.end)
ConstraintItem(
  id: cId('value'),
  startToEnd: cId('vGuide'),   // value starts at the guideline
  endToEnd: parent,
  topToTop: cId('label'),      // vertically aligned with label
  child: const Text('jane@example.com'),
)
```

```
┌──────────────── parent ──────────────────┐
│           40%     │                      │
│  [label]          │  [value]             │
│                   │                      │
└──────────────────────────────────────────┘
                  guideline
```

### 13.2 Horizontal guideline (positioned by y)

```dart
// Fixed 200px from the top
Guideline(
  id: cId('hGuide'),
  orientation: Axis.horizontal,
  begin: 200,
)

// Fixed 80px from the bottom
Guideline(
  id: cId('footer'),
  orientation: Axis.horizontal,
  end: 80,
)

// 30% from the top
Guideline(
  id: cId('mid'),
  orientation: Axis.horizontal,
  fraction: 0.3,
)
```

### 13.3 Positioning options

| Parameter | Behavior |
|---|---|
| `begin: px` | Fixed offset in logical pixels from the start/top edge |
| `end: px` | Fixed offset in logical pixels from the end/bottom edge |
| `fraction: f` | Position = parent dimension × f (0.0–1.0) |

Exactly **one** of `begin`, `end`, or `fraction` must be set.

### 13.4 Scroll mode limitation

When `ConstraintLayout` is inside `SingleChildScrollView`, the parent height is infinite. Horizontal guidelines using `fraction:` or `end:` resolve to `y = 0` because there is no known total height to take a fraction of. Use `begin:` for fixed-pixel offsets instead:

```dart
// In scroll mode: use begin: not fraction: for horizontal guidelines
Guideline(
  id: cId('hGuide'),
  orientation: Axis.horizontal,
  begin: 300,   // ✅ 300px from the top — works in scroll mode
  // fraction: 0.3  ← ❌ resolves to y=0 in scroll mode
)
```

---

## 14. Chains

A chain distributes a group of widgets along an axis with configurable spacing. Use `chainItems()` and spread its result into `ConstraintLayout.children`.

### 14.1 ChainStyle.spread

Equal spacing including outer gaps. Each item is positioned independently using bias `(2i+1)/(2n)`.

```
┌──────────────────────────────────────────────────┐
│    [A]       [B]       [C]       [D]    │
│  ← gap → ← gap → ← gap → ← gap → ← gap→│
└──────────────────────────────────────────────────┘
```

```dart
...chainItems(
  axis: Axis.horizontal,
  style: ChainStyle.spread,
  startAnchor: parent,
  endAnchor: parent,
  topAnchor: parent,
  bottomAnchor: parent,
  ids: [cId('a'), cId('b'), cId('c')],
  children: [
    _box('A', Colors.blue),
    _box('B', Colors.green),
    _box('C', Colors.orange),
  ],
),
```

### 14.2 ChainStyle.spreadInside

Equal spacing between items; no outer gaps. First item is flush with `startAnchor`, last item is flush with `endAnchor`.

```
┌──────────────────────────────────────────────────┐
│[A]          [B]          [C]          [D]│
│ ←── gap ──→ ←── gap ──→ ←── gap ──→     │
└──────────────────────────────────────────────────┘
```

```dart
...chainItems(
  axis: Axis.horizontal,
  style: ChainStyle.spreadInside,
  startAnchor: parent,
  endAnchor: parent,
  topAnchor: parent,
  ids: [cId('a'), cId('b'), cId('c')],
  children: [...],
),
```

### 14.3 ChainStyle.packed

Items are placed consecutively with no gap (other than `itemMargin`). Items start from `startAnchor`.

For a **single-item** packed chain, both anchors are set and `bias` centers it:

```
┌──────────────────────────────────────────────────┐
│               [  A  ]                            │  bias=0.5 → centered
└──────────────────────────────────────────────────┘
```

For **multi-item** packed chains, items pack consecutively from `startAnchor`:

```
┌──────────────────────────────────────────────────┐
│[A][B][C][D]                                      │
└──────────────────────────────────────────────────┘
```

> **Limitation**: Centering the entire multi-item group by `bias` requires knowing the total group width before layout, which is not supported in the single-pass layout engine. Use `ChainStyle.spread` with symmetric `startAnchor`/`endAnchor` if you need a centered group.

```dart
// Centered Cancel + Create buttons using packed chain
...chainItems(
  axis: Axis.horizontal,
  style: ChainStyle.packed,
  startAnchor: parent,
  endAnchor: parent,
  topAnchor: _divider,
  itemMargin: 12,        // 12px gap between buttons
  ids: [_cancelBtn, _submitBtn],
  children: [
    OutlinedButton(onPressed: () {}, child: const Text('Cancel')),
    FilledButton(onPressed: () {}, child: const Text('Submit')),
  ],
),
```

### 14.4 Vertical chains

```dart
// Vertical spread chain
...chainItems(
  axis: Axis.vertical,
  style: ChainStyle.spread,
  startAnchor: parent,   // treated as topAnchor
  endAnchor: parent,     // treated as bottomAnchor
  ids: [cId('x'), cId('y'), cId('z')],
  children: [...],
),
```

### 14.5 chainItems() parameters

| Parameter | Type | Default | Description |
|---|---|---|---|
| `axis` | `Axis` | required | `Axis.horizontal` or `Axis.vertical` |
| `ids` | `List<ConstraintId>` | required | One ID per child |
| `children` | `List<Widget>` | required | One widget per ID |
| `style` | `ChainStyle` | `spread` | Distribution style |
| `startAnchor` | `ConstraintId?` | null | Start boundary (left or top) |
| `endAnchor` | `ConstraintId?` | null | End boundary (right or bottom) |
| `topAnchor` | `ConstraintId?` | null | Top anchor for horizontal chains |
| `bottomAnchor` | `ConstraintId?` | null | Bottom anchor for horizontal chains |
| `bias` | `double` | 0.5 | For single-item packed centering |
| `itemMargin` | `double` | 0 | Spacing between items in packed style |
| `widthMode` | `ConstraintDimension` | `wrapContent` | Width mode for each item |
| `heightMode` | `ConstraintDimension` | `wrapContent` | Height mode for each item |

---

## 15. Scroll Support

Wrap `ConstraintLayout` in `SingleChildScrollView` to make the content scrollable. The layout detects the unbounded height constraint and automatically computes a wrap-content height equal to the bottom of the lowest child.

```dart
SingleChildScrollView(
  child: ConstraintLayout(
    children: [
      ConstraintItem(
        id: _header,
        topToTop: parent,
        startToStart: parent,
        endToEnd: parent,
        width: ConstraintDimension.matchConstraint,
        child: Container(height: 200, color: Colors.indigo),
      ),
      ConstraintItem(
        id: _content,
        topToBottom: _header,
        startToStart: parent,
        endToEnd: parent,
        marginTop: 16,
        width: ConstraintDimension.matchConstraint,
        child: const Text('Long content...'),
      ),
      // Save button — anchored below last content, NOT to parent bottom
      ConstraintItem(
        id: _saveBtn,
        topToBottom: _content,   // ← anchor to last content widget
        startToStart: parent,
        endToEnd: parent,
        marginTop: 32,
        marginBottom: 32,
        // bottomToBottom: parent ← ❌ WRONG — parent.bottom is infinite
        child: FilledButton(onPressed: () {}, child: const Text('Save')),
      ),
    ],
  ),
)
```

**Design guidelines for scroll mode:**

| Do | Don't |
|---|---|
| Anchor the last widget's `topToBottom` to the previous sibling | Use `bottomToBottom: parent` (parent height is infinite) |
| Use `begin:` for horizontal guidelines | Use `fraction:` or `end:` for horizontal guidelines |
| Use `width: matchConstraint` for full-width items | Use `width: matchParent` (works but less idiomatic) |
| Add `marginBottom` to the last widget to give breathing room | Forget bottom padding (content touches screen edge) |

---

## 16. Debug Tools

### debugShowIds

Set `debugShowIds: true` on `ConstraintLayout` to overlay each child's `ConstraintId` label in the top-left corner of its bounding box. Only active in debug builds.

```dart
ConstraintLayout(
  debugShowIds: true,   // shows ID labels in debug mode
  children: [
    ConstraintItem(id: cId('header'), ...),
    ConstraintItem(id: cId('body'), ...),
  ],
)
```

Labels appear in purple with a dark background for visibility against any background color.

---

## 17. Error Handling

The layout engine detects and reports two categories of errors at runtime:

### Circular dependency

If widget A's position depends on B, and B's position depends on A (directly or transitively), the topological sort detects the cycle and throws:

```
FlutterError: ConstraintLayout: Circular dependency detected.
Widgets involved in the cycle: id("btnA"), id("btnB")
Ensure no two widgets are mutually constrained to each other.
```

**Fix:** Break the cycle by removing one of the bidirectional references. Use chains or bias for symmetric spacing instead.

### Unknown ID reference

If a widget references an ID that is not present in the layout's children:

```
FlutterError: ConstraintLayout: Widget "myWidget" references unknown id "missing".
Available ids: id1, id2, id3
```

**Fix:** Ensure every referenced `ConstraintId` corresponds to a child of the same `ConstraintLayout`.

---

## 18. Complete Examples

### 18.1 Login Form

Classic login form with full-width inputs and a right-aligned "Forgot?" link.

```dart
const _logo      = ConstraintId('logo');
const _emailField= ConstraintId('emailField');
const _passField = ConstraintId('passField');
const _forgot    = ConstraintId('forgot');
const _loginBtn  = ConstraintId('loginBtn');

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ConstraintLayout(
        children: [
          // Logo — centered horizontally, 20% from top
          ConstraintItem(
            id: _logo,
            topToTop: parent,
            startToStart: parent,
            endToEnd: parent,
            verticalBias: 0.2,
            bottomToBottom: parent,
            child: const Icon(Icons.lock_outline, size: 72, color: Colors.indigo),
          ),

          // Email field — full width, below logo
          ConstraintItem(
            id: _emailField,
            topToBottom: _logo,
            startToStart: parent,
            endToEnd: parent,
            marginTop: 32,
            marginStart: 24,
            marginEnd: 24,
            width: ConstraintDimension.matchConstraint,
            child: TextField(
              decoration: InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
            ),
          ),

          // Password field — full width, below email
          ConstraintItem(
            id: _passField,
            topToBottom: _emailField,
            startToStart: parent,
            endToEnd: parent,
            marginTop: 16,
            marginStart: 24,
            marginEnd: 24,
            width: ConstraintDimension.matchConstraint,
            child: TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
              ),
            ),
          ),

          // Forgot? — right-aligned, below password
          ConstraintItem(
            id: _forgot,
            topToBottom: _passField,
            endToEnd: parent,
            marginTop: 8,
            marginEnd: 24,
            child: TextButton(
              onPressed: () {},
              child: const Text('Forgot password?'),
            ),
          ),

          // Login button — full width, below Forgot?
          ConstraintItem(
            id: _loginBtn,
            topToBottom: _forgot,
            startToStart: parent,
            endToEnd: parent,
            marginTop: 8,
            marginStart: 24,
            marginEnd: 24,
            width: ConstraintDimension.matchConstraint,
            child: FilledButton(
              onPressed: () {},
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              child: const Text('Log In'),
            ),
          ),
        ],
      ),
    );
  }
}
```

### 18.2 Scrollable Profile (Two-Column Form via Guideline)

```dart
const _vGuide    = ConstraintId('vGuide');
const _header    = ConstraintId('header');
const _avatar    = ConstraintId('avatar');
const _nameLabel = ConstraintId('name');
const _l1        = ConstraintId('l1');
const _v1        = ConstraintId('v1');
const _saveBtn   = ConstraintId('saveBtn');

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SingleChildScrollView(
        child: ConstraintLayout(
          children: [
            // Vertical guideline at 38% — label | value split
            Guideline(
              id: _vGuide,
              orientation: Axis.vertical,
              fraction: 0.38,
            ),

            // Header banner
            ConstraintItem(
              id: _header,
              topToTop: parent,
              startToStart: parent,
              endToEnd: parent,
              width: ConstraintDimension.matchConstraint,
              child: Container(
                height: 160,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),

            // Avatar — centered on header
            ConstraintItem(
              id: _avatar,
              topToTop: _header,
              bottomToBottom: _header,
              startToStart: parent,
              endToEnd: parent,
              child: const CircleAvatar(radius: 44, child: Icon(Icons.person, size: 48)),
            ),

            // Name label — centered below header
            ConstraintItem(
              id: _nameLabel,
              topToBottom: _header,
              startToStart: parent,
              endToEnd: parent,
              marginTop: 56,
              child: const Text('Jane Doe',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),

            // Email row — label ends at guideline, value starts at guideline
            ConstraintItem(
              id: _l1,
              topToBottom: _nameLabel,
              startToStart: parent,
              endToEnd: _vGuide,
              marginTop: 24,
              marginStart: 16,
              child: Text('Email',
                  style: TextStyle(color: Colors.grey[600])),
            ),
            ConstraintItem(
              id: _v1,
              topToTop: _l1,
              startToEnd: _vGuide,
              endToEnd: parent,
              marginStart: 8,
              child: const Text('jane@example.com'),
            ),

            // Save button — anchored below last row (NOT to parent.bottom)
            ConstraintItem(
              id: _saveBtn,
              topToBottom: _v1,
              startToStart: parent,
              endToEnd: parent,
              marginTop: 32,
              marginBottom: 32,
              marginStart: 24,
              marginEnd: 24,
              width: ConstraintDimension.matchConstraint,
              child: FilledButton(
                onPressed: () {},
                child: const Text('Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

### 18.3 Product Card (zIndex Overlay)

```dart
const _thumbnail = ConstraintId('thumbnail');
const _priceBadge= ConstraintId('priceBadge');
const _title     = ConstraintId('title');
const _addBtn    = ConstraintId('addBtn');

ConstraintLayout(
  children: [
    // 16:9 thumbnail fills full width
    ConstraintItem(
      id: _thumbnail,
      topToTop: parent,
      startToStart: parent,
      endToEnd: parent,
      width: ConstraintDimension.matchConstraint,
      aspectRatio: 16 / 9,
      child: Image.network('...'),
    ),

    // Price badge overlays the top-right of the thumbnail
    ConstraintItem(
      id: _priceBadge,
      topToTop: _thumbnail,
      endToEnd: parent,
      marginTop: 12,
      marginEnd: 12,
      zIndex: 10,   // paint on top of thumbnail
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(8)),
        child: const Text('\$299', style: TextStyle(color: Colors.white)),
      ),
    ),

    // Title below thumbnail
    ConstraintItem(
      id: _title,
      topToBottom: _thumbnail,
      startToStart: parent,
      endToEnd: parent,
      marginTop: 12,
      marginStart: 16,
      marginEnd: 16,
      width: ConstraintDimension.matchConstraint,
      child: const Text('Wireless Headphones',
          style: TextStyle(fontWeight: FontWeight.bold)),
    ),

    // Add to cart button
    ConstraintItem(
      id: _addBtn,
      topToBottom: _title,
      startToStart: parent,
      endToEnd: parent,
      marginTop: 12,
      marginStart: 16,
      marginEnd: 16,
      marginBottom: 16,
      width: ConstraintDimension.matchConstraint,
      child: FilledButton(onPressed: () {}, child: const Text('Add to Cart')),
    ),
  ],
)
```

### 18.4 Centered Button Group (Packed Chain)

```dart
const _cancelBtn = ConstraintId('cancelBtn');
const _submitBtn = ConstraintId('submitBtn');
const _divider   = ConstraintId('divider');

ConstraintLayout(
  children: [
    // ... form rows above ...

    ConstraintItem(
      id: _divider,
      topToBottom: _lastField,
      startToStart: parent,
      endToEnd: parent,
      marginTop: 24,
      width: ConstraintDimension.matchConstraint,
      height: const ConstraintDimension.fixed(1),
      child: const Divider(),
    ),

    // Packed chain — Cancel + Submit centered as a group
    ...chainItems(
      axis: Axis.horizontal,
      style: ChainStyle.packed,
      startAnchor: parent,
      endAnchor: parent,
      topAnchor: _divider,
      itemMargin: 12,
      ids: [_cancelBtn, _submitBtn],
      children: [
        OutlinedButton(
          onPressed: () {},
          style: OutlinedButton.styleFrom(minimumSize: const Size(120, 48)),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {},
          style: FilledButton.styleFrom(minimumSize: const Size(120, 48)),
          child: const Text('Submit'),
        ),
      ],
    ),
  ],
)
```

---

## 19. API Reference

### Exported symbols

| Symbol | Kind | Description |
|---|---|---|
| `ConstraintLayout` | Widget | Container; place all constrained children inside |
| `ConstraintItem` | Widget | Wrapper for each child; holds constraint data |
| `ConstraintId` | Class | Type-safe widget identifier |
| `cId(String)` | Function | Shorthand for `ConstraintId(name)` |
| `parent` | Const | Reserved ID for the layout's own edges |
| `ConstraintData` | Class | Full constraint configuration data object |
| `GuidelineConfig` | Class | Internal guideline positioning config |
| `ConstraintDimension` | Class | Size mode value object |
| `ConstraintSizeMode` | Enum | `wrapContent`, `matchParent`, `matchConstraint`, `fixed` |
| `Guideline` | Widget | Zero-size virtual anchor widget |
| `chainItems()` | Function | Generates `List<Widget>` for a constraint chain |
| `ChainStyle` | Enum | `spread`, `spreadInside`, `packed` |

### ConstraintLayout properties

| Property | Type | Default | Description |
|---|---|---|---|
| `children` | `List<Widget>` | `[]` | Must be `ConstraintItem` or `Guideline` widgets |
| `debugShowIds` | `bool` | `false` | Overlay ID labels (debug builds only) |

### ConstraintDimension constants

| Constant | Equivalent | Description |
|---|---|---|
| `ConstraintDimension.wrapContent` | `wrap_content` | Child sizes itself |
| `ConstraintDimension.matchParent` | `match_parent` | Full parent size on this axis |
| `ConstraintDimension.matchConstraint` | `0dp` | Fill space between two anchors |
| `ConstraintDimension.fixed(px)` | explicit dp | Exact logical pixel size |

### Constraint naming cheat sheet

```
startToStart  → my START  aligns with X's START
startToEnd    → my START  aligns with X's END   (I am after X)
endToEnd      → my END    aligns with X's END
endToStart    → my END    aligns with X's START  (I am before X)

topToTop      → my TOP    aligns with X's TOP
topToBottom   → my TOP    aligns with X's BOTTOM (I am below X)
bottomToBottom→ my BOTTOM aligns with X's BOTTOM
bottomToTop   → my BOTTOM aligns with X's TOP    (I am above X)
```

---

*This library implements a constraint-based layout engine in pure Flutter with no third-party dependencies.*
