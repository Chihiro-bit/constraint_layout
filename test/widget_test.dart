import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:constraint_layout/constraint_layout.dart';

// ── IDs and keys shared across tests ─────────────────────────────────────────

const _id1 = ConstraintId('id1');
const _id2 = ConstraintId('id2');
const _id3 = ConstraintId('id3');
const _guideId = ConstraintId('guide');

const _k1 = Key('k1');
const _k2 = Key('k2');
const _k3 = Key('k3');

// ── Helpers ───────────────────────────────────────────────────────────────────

/// Pump a [ConstraintLayout] of fixed size [w]×[h] with the given [children].
/// Uses [Align.topLeft] so the layout's origin is at (0,0) globally.
Future<void> _pump(
  WidgetTester tester,
  List<Widget> children, {
  double w = 400,
  double h = 400,
}) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: w,
          height: h,
          child: ConstraintLayout(children: children),
        ),
      ),
    ),
  );
}

/// Returns [key]'s rect in the [ConstraintLayout]'s local coordinate system.
Rect _rect(WidgetTester tester, Key key) {
  final box = tester.renderObject<RenderBox>(find.byKey(key));
  final clBox =
      tester.renderObject<RenderBox>(find.byType(ConstraintLayout));
  final topLeft = clBox.globalToLocal(box.localToGlobal(Offset.zero));
  return topLeft & box.size;
}

// ── Tests ──────────────────────────────────────────────────────────────────────

void main() {
  // ── Parent anchors ───────────────────────────────────────────────────────────

  testWidgets('center in parent — both axes', (tester) async {
    await _pump(tester, [
      ConstraintItem(
        id: _id1,
        topToTop: parent,
        bottomToBottom: parent,
        startToStart: parent,
        endToEnd: parent,
        child: const SizedBox(key: _k1, width: 100, height: 100),
      ),
    ]);
    // space = 400 - 100 = 300; bias=0.5 → offset = 150
    expect(_rect(tester, _k1), Rect.fromLTWH(150, 150, 100, 100));
  });

  testWidgets('top-start with margins', (tester) async {
    await _pump(tester, [
      ConstraintItem(
        id: _id1,
        topToTop: parent,
        startToStart: parent,
        marginTop: 20,
        marginStart: 30,
        child: const SizedBox(key: _k1, width: 80, height: 60),
      ),
    ]);
    expect(_rect(tester, _k1), Rect.fromLTWH(30, 20, 80, 60));
  });

  testWidgets('bottom-end anchor with margins', (tester) async {
    await _pump(tester, [
      ConstraintItem(
        id: _id1,
        bottomToBottom: parent,
        endToEnd: parent,
        marginBottom: 10,
        marginEnd: 10,
        child: const SizedBox(key: _k1, width: 80, height: 60),
      ),
    ]);
    // left = 400 - 10 - 80 = 310; top = 400 - 10 - 60 = 330
    expect(_rect(tester, _k1), Rect.fromLTWH(310, 330, 80, 60));
  });

  // ── Bias ─────────────────────────────────────────────────────────────────────

  testWidgets('horizontalBias=0.0 → flush start', (tester) async {
    await _pump(tester, [
      ConstraintItem(
        id: _id1,
        startToStart: parent,
        endToEnd: parent,
        topToTop: parent,
        horizontalBias: 0.0,
        child: const SizedBox(key: _k1, width: 100, height: 50),
      ),
    ]);
    expect(_rect(tester, _k1).left, 0.0);
  });

  testWidgets('horizontalBias=1.0 → flush end', (tester) async {
    await _pump(tester, [
      ConstraintItem(
        id: _id1,
        startToStart: parent,
        endToEnd: parent,
        topToTop: parent,
        horizontalBias: 1.0,
        child: const SizedBox(key: _k1, width: 100, height: 50),
      ),
    ]);
    expect(_rect(tester, _k1).left, 300.0); // 400 - 100
  });

  testWidgets('horizontalBias=0.25 → quarter position', (tester) async {
    await _pump(tester, [
      ConstraintItem(
        id: _id1,
        startToStart: parent,
        endToEnd: parent,
        topToTop: parent,
        horizontalBias: 0.25,
        child: const SizedBox(key: _k1, width: 100, height: 50),
      ),
    ]);
    // space = 300; left = 300 * 0.25 = 75
    expect(_rect(tester, _k1).left, 75.0);
  });

  testWidgets('verticalBias=0.0 → flush top', (tester) async {
    await _pump(tester, [
      ConstraintItem(
        id: _id1,
        topToTop: parent,
        bottomToBottom: parent,
        startToStart: parent,
        verticalBias: 0.0,
        child: const SizedBox(key: _k1, width: 60, height: 80),
      ),
    ]);
    expect(_rect(tester, _k1).top, 0.0);
  });

  testWidgets('verticalBias=1.0 → flush bottom', (tester) async {
    await _pump(tester, [
      ConstraintItem(
        id: _id1,
        topToTop: parent,
        bottomToBottom: parent,
        startToStart: parent,
        verticalBias: 1.0,
        child: const SizedBox(key: _k1, width: 60, height: 80),
      ),
    ]);
    expect(_rect(tester, _k1).top, 320.0); // 400 - 80
  });

  // ── Sibling anchors ──────────────────────────────────────────────────────────

  testWidgets('topToBottom + marginTop chains vertically', (tester) async {
    await _pump(tester, [
      ConstraintItem(
        id: _id1,
        topToTop: parent,
        startToStart: parent,
        child: const SizedBox(key: _k1, width: 100, height: 80),
      ),
      ConstraintItem(
        id: _id2,
        topToBottom: _id1,
        startToStart: parent,
        marginTop: 16,
        child: const SizedBox(key: _k2, width: 100, height: 40),
      ),
    ]);
    expect(_rect(tester, _k1), Rect.fromLTWH(0, 0, 100, 80));
    expect(_rect(tester, _k2).top, 96.0); // 0 + 80 + 16
  });

  testWidgets('startToEnd + marginStart chains horizontally', (tester) async {
    await _pump(tester, [
      ConstraintItem(
        id: _id1,
        startToStart: parent,
        topToTop: parent,
        child: const SizedBox(key: _k1, width: 120, height: 50),
      ),
      ConstraintItem(
        id: _id2,
        startToEnd: _id1,
        topToTop: parent,
        marginStart: 8,
        child: const SizedBox(key: _k2, width: 80, height: 50),
      ),
    ]);
    expect(_rect(tester, _k2).left, 128.0); // 120 + 8
  });

  testWidgets('endToStart positions widget to the left of sibling', (tester) async {
    await _pump(tester, [
      ConstraintItem(
        id: _id1,
        endToEnd: parent,
        topToTop: parent,
        child: const SizedBox(key: _k1, width: 100, height: 50),
      ),
      ConstraintItem(
        id: _id2,
        endToStart: _id1,
        topToTop: parent,
        marginEnd: 10,
        child: const SizedBox(key: _k2, width: 80, height: 50),
      ),
    ]);
    // id1.left = 400 - 100 = 300
    // id2.right = 300 - 10 = 290 → id2.left = 290 - 80 = 210
    expect(_rect(tester, _k2).left, closeTo(210.0, 0.01));
  });

  testWidgets('topToTop aligns tops with sibling', (tester) async {
    await _pump(tester, [
      ConstraintItem(
        id: _id1,
        topToTop: parent,
        startToStart: parent,
        marginTop: 50,
        child: const SizedBox(key: _k1, width: 60, height: 100),
      ),
      ConstraintItem(
        id: _id2,
        topToTop: _id1,
        startToEnd: _id1,
        child: const SizedBox(key: _k2, width: 60, height: 40),
      ),
    ]);
    // id2 top aligns with id1 top = 50
    expect(_rect(tester, _k2).top, 50.0);
  });

  // ── matchConstraint ──────────────────────────────────────────────────────────

  testWidgets('matchConstraint width fills between anchors', (tester) async {
    await _pump(tester, [
      ConstraintItem(
        id: _id1,
        startToStart: parent,
        endToEnd: parent,
        topToTop: parent,
        marginStart: 20,
        marginEnd: 30,
        width: ConstraintDimension.matchConstraint,
        child: SizedBox(key: _k1, height: 50),
      ),
    ]);
    expect(_rect(tester, _k1).width, 350.0); // 400 - 20 - 30
    expect(_rect(tester, _k1).left, 20.0);
  });

  testWidgets('matchConstraint height fills between anchors', (tester) async {
    await _pump(tester, [
      ConstraintItem(
        id: _id1,
        topToTop: parent,
        bottomToBottom: parent,
        startToStart: parent,
        marginTop: 10,
        marginBottom: 20,
        height: ConstraintDimension.matchConstraint,
        child: SizedBox(key: _k1, width: 50),
      ),
    ]);
    expect(_rect(tester, _k1).height, 370.0); // 400 - 10 - 20
    expect(_rect(tester, _k1).top, 10.0);
  });

  // ── Guideline ────────────────────────────────────────────────────────────────

  testWidgets('vertical guideline fraction=0.5 divides parent', (tester) async {
    await _pump(tester, [
      Guideline(id: _guideId, orientation: Axis.vertical, fraction: 0.5),
      ConstraintItem(
        id: _id1,
        startToEnd: _guideId,
        endToEnd: parent,
        topToTop: parent,
        child: const SizedBox(key: _k1, width: 100, height: 50),
      ),
    ]);
    // Right half = 200px wide; 100px child centered → left = 200 + 50 = 250
    expect(_rect(tester, _k1).left, 250.0);
  });

  testWidgets('vertical guideline begin: fixed offset', (tester) async {
    await _pump(tester, [
      Guideline(id: _guideId, orientation: Axis.vertical, begin: 120),
      ConstraintItem(
        id: _id1,
        startToEnd: _guideId,
        topToTop: parent,
        child: const SizedBox(key: _k1, width: 80, height: 50),
      ),
    ]);
    expect(_rect(tester, _k1).left, 120.0);
  });

  testWidgets('vertical guideline end: fixed offset from right', (tester) async {
    await _pump(tester, [
      Guideline(id: _guideId, orientation: Axis.vertical, end: 100),
      ConstraintItem(
        id: _id1,
        endToStart: _guideId,
        topToTop: parent,
        child: const SizedBox(key: _k1, width: 80, height: 50),
      ),
    ]);
    // guideline x = 400 - 100 = 300; child right = 300, left = 220
    expect(_rect(tester, _k1).left, 220.0);
  });

  testWidgets('horizontal guideline begin: fixed offset from top', (tester) async {
    await _pump(tester, [
      Guideline(id: _guideId, orientation: Axis.horizontal, begin: 150),
      ConstraintItem(
        id: _id1,
        topToBottom: _guideId,
        startToStart: parent,
        child: const SizedBox(key: _k1, width: 80, height: 50),
      ),
    ]);
    expect(_rect(tester, _k1).top, 150.0);
  });

  // ── Gone ─────────────────────────────────────────────────────────────────────

  testWidgets('gone widget is size zero and sibling treats it as zero', (tester) async {
    await _pump(tester, [
      ConstraintItem(
        id: _id1,
        topToTop: parent,
        startToStart: parent,
        gone: true,
        child: const SizedBox(key: _k1, width: 200, height: 200),
      ),
      ConstraintItem(
        id: _id2,
        topToBottom: _id1,
        startToStart: parent,
        marginTop: 10,
        child: const SizedBox(key: _k2, width: 80, height: 50),
      ),
    ]);
    expect(_rect(tester, _k1).size, Size.zero);
    // Gone widget at (0,0) with size 0 → id2 top = 0 + 0 + 10 = 10
    expect(_rect(tester, _k2).top, 10.0);
  });

  // ── Aspect ratio ─────────────────────────────────────────────────────────────

  testWidgets('aspectRatio 2.0 with fixed width → height = width/2', (tester) async {
    await _pump(tester, [
      ConstraintItem(
        id: _id1,
        topToTop: parent,
        startToStart: parent,
        width: ConstraintDimension.fixed(200),
        aspectRatio: 2.0,
        child: SizedBox(key: _k1),
      ),
    ]);
    expect(_rect(tester, _k1).width, 200.0);
    expect(_rect(tester, _k1).height, 100.0); // 200 / 2
  });

  testWidgets('aspectRatio 0.5 with fixed height → width = height*0.5', (tester) async {
    await _pump(tester, [
      ConstraintItem(
        id: _id1,
        topToTop: parent,
        startToStart: parent,
        height: ConstraintDimension.fixed(200),
        aspectRatio: 0.5,
        child: SizedBox(key: _k1),
      ),
    ]);
    expect(_rect(tester, _k1).height, 200.0);
    expect(_rect(tester, _k1).width, 100.0); // 200 * 0.5
  });

  // ── Scroll (wrap-content height) ─────────────────────────────────────────────

  testWidgets('inside SingleChildScrollView — height wraps content', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 400,
            height: 200, // viewport height (smaller than content)
            child: SingleChildScrollView(
              child: ConstraintLayout(
                children: [
                  ConstraintItem(
                    id: _id1,
                    topToTop: parent,
                    startToStart: parent,
                    child: const SizedBox(key: _k1, width: 100, height: 500),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    final clBox =
        tester.renderObject<RenderBox>(find.byType(ConstraintLayout));
    // ConstraintLayout height should equal the tallest child's bottom
    expect(clBox.size.height, 500.0);
  });

  testWidgets('scroll mode — multiple children, height = max bottom', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 400,
            height: 200,
            child: SingleChildScrollView(
              child: ConstraintLayout(
                children: [
                  ConstraintItem(
                    id: _id1,
                    topToTop: parent,
                    startToStart: parent,
                    child: const SizedBox(key: _k1, width: 100, height: 300),
                  ),
                  ConstraintItem(
                    id: _id2,
                    topToBottom: _id1,
                    startToStart: parent,
                    marginTop: 20,
                    child: const SizedBox(key: _k2, width: 100, height: 150),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    final clBox =
        tester.renderObject<RenderBox>(find.byType(ConstraintLayout));
    // Height = 0 + 300 + 20 + 150 = 470
    expect(clBox.size.height, 470.0);
  });

  // ── Error detection ──────────────────────────────────────────────────────────

  // Override FlutterError.onError for error tests so that cascade failures
  // (parent widgets failing to size after the primary error) don't reach
  // _pendingException and fail the test for the wrong reason.
  Future<List<FlutterErrorDetails>> captureErrors(
    WidgetTester tester,
    Future<void> Function() body,
  ) async {
    final errors = <FlutterErrorDetails>[];
    final saved = FlutterError.onError;
    FlutterError.onError = errors.add;
    addTearDown(() => FlutterError.onError = saved);
    await body();
    return errors;
  }

  testWidgets('circular dependency throws FlutterError', (tester) async {
    final errors = await captureErrors(tester, () => _pump(tester, [
      ConstraintItem(
        id: _id1,
        startToEnd: _id2, // id1 → id2
        topToTop: parent,
        child: const SizedBox(key: _k1, width: 50, height: 50),
      ),
      ConstraintItem(
        id: _id2,
        startToEnd: _id1, // id2 → id1 (cycle)
        topToTop: parent,
        child: const SizedBox(key: _k2, width: 50, height: 50),
      ),
    ]));
    // First error should be the circular-dependency FlutterError; subsequent
    // errors are cascade failures from the unsized render tree.
    expect(errors, isNotEmpty);
    expect(errors.first.exception, isA<FlutterError>());
    expect(
      (errors.first.exception as FlutterError).message,
      contains('Circular dependency'),
    );
  });

  testWidgets('reference to unknown id throws FlutterError', (tester) async {
    const missing = ConstraintId('does_not_exist');
    final errors = await captureErrors(tester, () => _pump(tester, [
      ConstraintItem(
        id: _id1,
        startToEnd: missing,
        topToTop: parent,
        child: const SizedBox(key: _k1, width: 50, height: 50),
      ),
    ]));
    expect(errors, isNotEmpty);
    expect(errors.first.exception, isA<FlutterError>());
    expect(
      (errors.first.exception as FlutterError).message,
      contains('unknown id'),
    );
  });

  // ── Chain: spread ─────────────────────────────────────────────────────────────

  testWidgets('horizontal spread chain — evenly distributed by bias', (tester) async {
    await _pump(tester, [
      ...chainItems(
        axis: Axis.horizontal,
        ids: [_id1, _id2, _id3],
        children: [
          const SizedBox(key: _k1, width: 60, height: 40),
          const SizedBox(key: _k2, width: 60, height: 40),
          const SizedBox(key: _k3, width: 60, height: 40),
        ],
        style: ChainStyle.spread,
        startAnchor: parent,
        endAnchor: parent,
        topAnchor: parent,
      ),
    ]);
    // For n=3: bias = 1/6, 3/6, 5/6; space = 400 - 60 = 340
    // left[0] = 340/6 ≈ 56.67, left[1] = 170, left[2] = 340*5/6 ≈ 283.33
    expect(_rect(tester, _k1).left, closeTo(56.67, 0.1));
    expect(_rect(tester, _k2).left, closeTo(170.0, 0.1));
    expect(_rect(tester, _k3).left, closeTo(283.33, 0.1));
  });

  testWidgets('vertical spread chain — evenly distributed', (tester) async {
    await _pump(tester, [
      ...chainItems(
        axis: Axis.vertical,
        ids: [_id1, _id2, _id3],
        children: [
          const SizedBox(key: _k1, width: 60, height: 40),
          const SizedBox(key: _k2, width: 60, height: 40),
          const SizedBox(key: _k3, width: 60, height: 40),
        ],
        style: ChainStyle.spread,
        startAnchor: parent,
        endAnchor: parent,
      ),
    ]);
    // space = 400 - 40 = 360; bias = 1/6, 3/6, 5/6
    // top[0] = 360/6 = 60, top[1] = 180, top[2] = 300
    expect(_rect(tester, _k1).top, closeTo(60.0, 0.1));
    expect(_rect(tester, _k2).top, closeTo(180.0, 0.1));
    expect(_rect(tester, _k3).top, closeTo(300.0, 0.1));
  });

  // ── Chain: spreadInside ────────────────────────────────────────────────────────

  testWidgets('horizontal spreadInside — first flush start, last flush end', (tester) async {
    await _pump(tester, [
      ...chainItems(
        axis: Axis.horizontal,
        ids: [_id1, _id2, _id3],
        children: [
          const SizedBox(key: _k1, width: 60, height: 40),
          const SizedBox(key: _k2, width: 60, height: 40),
          const SizedBox(key: _k3, width: 60, height: 40),
        ],
        style: ChainStyle.spreadInside,
        startAnchor: parent,
        endAnchor: parent,
        topAnchor: parent,
      ),
    ]);
    // bias = 0, 0.5, 1.0; space = 340
    // left[0] = 0, left[1] = 170, left[2] = 340
    expect(_rect(tester, _k1).left, 0.0);
    expect(_rect(tester, _k2).left, closeTo(170.0, 0.1));
    expect(_rect(tester, _k3).left, closeTo(340.0, 0.1)); // right edge = 400
  });

  // ── Chain: packed ──────────────────────────────────────────────────────────────

  testWidgets('horizontal packed chain — items consecutive, no gaps', (tester) async {
    await _pump(tester, [
      ...chainItems(
        axis: Axis.horizontal,
        ids: [_id1, _id2, _id3],
        children: [
          const SizedBox(key: _k1, width: 60, height: 40),
          const SizedBox(key: _k2, width: 60, height: 40),
          const SizedBox(key: _k3, width: 60, height: 40),
        ],
        style: ChainStyle.packed,
        startAnchor: parent,
        endAnchor: parent,
        topAnchor: parent,
      ),
    ]);
    final r1 = _rect(tester, _k1);
    final r2 = _rect(tester, _k2);
    final r3 = _rect(tester, _k3);
    // Items should be consecutive (right[i] == left[i+1]) and all fit in parent
    expect(r1.left, 0.0);
    expect(r2.left, closeTo(r1.right, 0.01));
    expect(r3.left, closeTo(r2.right, 0.01));
    expect(r3.right, lessThanOrEqualTo(400.0 + 0.01));
  });

  testWidgets('vertical packed chain — items consecutive', (tester) async {
    await _pump(tester, [
      ...chainItems(
        axis: Axis.vertical,
        ids: [_id1, _id2, _id3],
        children: [
          const SizedBox(key: _k1, width: 60, height: 40),
          const SizedBox(key: _k2, width: 60, height: 40),
          const SizedBox(key: _k3, width: 60, height: 40),
        ],
        style: ChainStyle.packed,
        startAnchor: parent,
        endAnchor: parent,
      ),
    ]);
    final r1 = _rect(tester, _k1);
    final r2 = _rect(tester, _k2);
    final r3 = _rect(tester, _k3);
    expect(r1.top, 0.0);
    expect(r2.top, closeTo(r1.bottom, 0.01));
    expect(r3.top, closeTo(r2.bottom, 0.01));
  });

  testWidgets('single-item packed with bias=0.5 centers it', (tester) async {
    await _pump(tester, [
      ...chainItems(
        axis: Axis.horizontal,
        ids: [_id1],
        children: [const SizedBox(key: _k1, width: 100, height: 50)],
        style: ChainStyle.packed,
        startAnchor: parent,
        endAnchor: parent,
        topAnchor: parent,
        bias: 0.5,
      ),
    ]);
    // n=1 → both anchors set; space = 300; left = 150
    expect(_rect(tester, _k1).left, closeTo(150.0, 0.1));
  });

  testWidgets('packed chain with itemMargin — gaps between items', (tester) async {
    await _pump(tester, [
      ...chainItems(
        axis: Axis.horizontal,
        ids: [_id1, _id2],
        children: [
          const SizedBox(key: _k1, width: 80, height: 40),
          const SizedBox(key: _k2, width: 80, height: 40),
        ],
        style: ChainStyle.packed,
        startAnchor: parent,
        topAnchor: parent,
        itemMargin: 12,
      ),
    ]);
    final r1 = _rect(tester, _k1);
    final r2 = _rect(tester, _k2);
    expect(r1.left, 0.0);
    expect(r2.left, r1.right + 12);
  });

  // ── debugShowIds ─────────────────────────────────────────────────────────────

  testWidgets('debugShowIds renders without error', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          width: 400,
          height: 400,
          child: ConstraintLayout(
            debugShowIds: true,
            children: [
              ConstraintItem(
                id: _id1,
                topToTop: parent,
                startToStart: parent,
                child: const SizedBox(key: _k1, width: 100, height: 50),
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.byType(ConstraintLayout), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
