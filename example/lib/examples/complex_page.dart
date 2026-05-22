import 'package:flutter/material.dart';
import 'package:constraint_layout/constraint_layout.dart';

// ── Type-safe ids ─────────────────────────────────────────────────────────────
// _card is defined but used only as a conceptual container — layout uses parent
const _thumbnail = ConstraintId('thumbnail');
const _tag = ConstraintId('tag');
const _title = ConstraintId('title');
const _meta = ConstraintId('meta');
const _ratingBar = ConstraintId('ratingBar');
const _ratingLabel = ConstraintId('ratingLabel');
const _priceOld = ConstraintId('priceOld');
const _price = ConstraintId('price');
const _cartBtn = ConstraintId('cartBtn');
const _wishlistBtn = ConstraintId('wishlistBtn');
const _hGuide = ConstraintId('hGuide');

/// A product card that shows multiple inter-widget constraints in action.
///
/// Demonstrates:
/// - Horizontal guideline splitting thumbnail / info sections
/// - Overlapping widgets with [ConstraintData.zIndex]
/// - [startToEnd] to place widgets side-by-side
/// - Vertical centering between siblings ([topToTop] + [bottomToBottom])
/// - Bias for fine-tuned positioning
/// - [aspectRatio] to preserve thumbnail proportions
class ComplexPage extends StatelessWidget {
  const ComplexPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product Card')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildCard(context),
            const SizedBox(height: 16),
            _buildBiasDemo(context),
            const SizedBox(height: 16),
            _buildChainDemo(context),
          ],
        ),
      ),
    );
  }

  // ── Product card ────────────────────────────────────────────────────────
  Widget _buildCard(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 4,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SizedBox(
        width: double.infinity,
        child: ConstraintLayout(
          children: [
            // ── Background thumbnail (aspect-ratio preserved) ───────────────
            ConstraintItem(
              id: _thumbnail,
              topToTop: parent,
              startToStart: parent,
              endToEnd: parent,
              width: ConstraintDimension.matchConstraint,
              aspectRatio: 16 / 9,
              child: Container(
                color: Colors.indigo.shade100,
                child: const Icon(Icons.image, size: 80, color: Colors.indigo),
              ),
            ),

            // ── Horizontal guideline 40px above thumbnail bottom ────────────
            // Acts as a split line between image and info zones.
            Guideline(id: _hGuide, orientation: Axis.horizontal, end: 40),

            // ── Category tag — overlaps thumbnail / info boundary ───────────
            ConstraintItem(
              id: _tag,
              bottomToTop: _hGuide,
              startToStart: parent,
              marginBottom: 8,
              marginStart: 16,
              zIndex: 10, // paint on top of thumbnail
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('Electronics',
                    style: TextStyle(color: Colors.white, fontSize: 12)),
              ),
            ),

            // ── Price badge — top-right of thumbnail ────────────────────────
            ConstraintItem(
              id: _price,
              topToTop: _thumbnail,
              endToEnd: parent,
              marginTop: 12,
              marginEnd: 12,
              zIndex: 10,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('\$299',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),

            // ── Strikethrough old price — left of price badge ───────────────
            ConstraintItem(
              id: _priceOld,
              topToTop: _price,
              bottomToBottom: _price,
              endToStart: _price,
              marginEnd: 6,
              zIndex: 10,
              child: Text('\$499',
                  style: TextStyle(
                    color: Colors.white70,
                    decoration: TextDecoration.lineThrough,
                  )),
            ),

            // ── Product title ───────────────────────────────────────────────
            ConstraintItem(
              id: _title,
              topToBottom: _thumbnail,
              startToStart: parent,
              endToEnd: parent,
              marginTop: 12,
              marginStart: 16,
              marginEnd: 16,
              width: ConstraintDimension.matchConstraint,
              child: Text(
                'Wireless Noise-Cancelling Headphones',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // ── Meta (sold count) ───────────────────────────────────────────
            ConstraintItem(
              id: _meta,
              topToBottom: _title,
              startToStart: _title,
              marginTop: 4,
              child: Text('2,841 sold',
                  style: TextStyle(color: Colors.grey[500], fontSize: 12)),
            ),

            // ── Rating stars ────────────────────────────────────────────────
            ConstraintItem(
              id: _ratingBar,
              topToBottom: _meta,
              startToStart: _title,
              marginTop: 8,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  5,
                  (i) => Icon(
                    i < 4 ? Icons.star : Icons.star_half,
                    color: Colors.amber,
                    size: 16,
                  ),
                ),
              ),
            ),

            // ── Rating label — vertically centered with stars ────────────────
            ConstraintItem(
              id: _ratingLabel,
              topToTop: _ratingBar,
              bottomToBottom: _ratingBar,
              startToEnd: _ratingBar,
              marginStart: 6,
              child: Text('4.5 (1.2k)',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12)),
            ),

            // ── Wishlist button — pinned to right, vertically centered ────────
            ConstraintItem(
              id: _wishlistBtn,
              topToTop: _ratingBar,
              bottomToBottom: _ratingBar,
              endToEnd: parent,
              marginEnd: 16,
              child: IconButton(
                icon: const Icon(Icons.favorite_border),
                onPressed: () {},
                color: Colors.redAccent,
              ),
            ),

            // ── Add to cart button ──────────────────────────────────────────
            ConstraintItem(
              id: _cartBtn,
              topToBottom: _ratingBar,
              startToStart: parent,
              endToEnd: parent,
              marginTop: 12,
              marginStart: 16,
              marginEnd: 16,
              marginBottom: 16,
              width: ConstraintDimension.matchConstraint,
              child: FilledButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.shopping_cart_outlined),
                label: const Text('Add to Cart'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Bias demo ──────────────────────────────────────────────────────────────
  Widget _buildBiasDemo(BuildContext context) {
    const dot0 = ConstraintId('dot0');
    const dot25 = ConstraintId('dot25');
    const dot50 = ConstraintId('dot50');
    const dot75 = ConstraintId('dot75');
    const dot100 = ConstraintId('dot100');
    const biasLabel = ConstraintId('biasLabel');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bias demo',
                style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            SizedBox(
              height: 100,
              child: ConstraintLayout(
                children: [
                  ConstraintItem(
                    id: biasLabel,
                    topToTop: parent,
                    startToStart: parent,
                    child: const Text('bias →',
                        style: TextStyle(fontSize: 10, color: Colors.grey)),
                  ),
                  for (final (id, bias, label) in [
                    (dot0, 0.0, '0.0'),
                    (dot25, 0.25, '0.25'),
                    (dot50, 0.5, '0.5'),
                    (dot75, 0.75, '0.75'),
                    (dot100, 1.0, '1.0'),
                  ])
                    ConstraintItem(
                      id: id,
                      topToBottom: biasLabel,
                      bottomToBottom: parent,
                      startToStart: parent,
                      endToEnd: parent,
                      horizontalBias: bias,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: const BoxDecoration(
                              color: Colors.indigo,
                              shape: BoxShape.circle,
                            ),
                          ),
                          Text(label,
                              style: const TextStyle(fontSize: 8)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Chain demo ─────────────────────────────────────────────────────────────
  Widget _buildChainDemo(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Horizontal chain (spread)',
                style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            SizedBox(
              height: 60,
              child: ConstraintLayout(
                children: [
                  ...chainItems(
                    axis: Axis.horizontal,
                    style: ChainStyle.spread,
                    startAnchor: parent,
                    endAnchor: parent,
                    topAnchor: parent,
                    bottomAnchor: parent,
                    ids: [
                      cId('ca'),
                      cId('cb'),
                      cId('cc'),
                    ],
                    children: [
                      _chainBox('A', Colors.blue),
                      _chainBox('B', Colors.green),
                      _chainBox('C', Colors.orange),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text('Vertical chain (spread inside)',
                style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            SizedBox(
              height: 180,
              child: ConstraintLayout(
                children: [
                  ...chainItems(
                    axis: Axis.vertical,
                    style: ChainStyle.spreadInside,
                    startAnchor: parent,
                    endAnchor: parent,
                    topAnchor: parent,
                    bottomAnchor: parent,
                    ids: [cId('va'), cId('vb'), cId('vc')],
                    children: [
                      _chainBox('X', Colors.purple),
                      _chainBox('Y', Colors.red),
                      _chainBox('Z', Colors.teal),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chainBox(String label, Color color) {
    return Container(
      width: 48,
      height: 48,
      decoration:
          BoxDecoration(color: color.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
      child: Center(
          child: Text(label,
              style: TextStyle(
                  fontWeight: FontWeight.bold, color: color))),
    );
  }
}
