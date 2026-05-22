import 'package:flutter/material.dart';
import 'package:constraint_layout/constraint_layout.dart';
import 'product_data.dart';
import 'product_detail_page.dart';

// ── Card-level constraint IDs ─────────────────────────────────────────────────
// Reused per card — each card has its own ConstraintLayout scope, so there is
// no ID conflict between cells.
const _cHG = ConstraintId('cHG'); // horizontal guideline splitting image / content
const _cImg = ConstraintId('cImg'); // gradient image fill (matchConstraint × matchConstraint)
const _cDisc = ConstraintId('cDisc'); // discount badge — top-right, zIndex=10
const _cCat = ConstraintId('cCat'); // category tag — bottom-left of image, zIndex=10
const _cName = ConstraintId('cName'); // product name, matchConstraint width
const _cRating = ConstraintId('cRating'); // star row
const _cRatingLbl = ConstraintId('cRatingLbl'); // "4.5 (1.2k)" — sibling-centered
const _cPNew = ConstraintId('cPNew'); // new price
const _cPOld = ConstraintId('cPOld'); // old price (strikethrough) — sibling-centered
const _cWish = ConstraintId('cWish'); // wishlist icon — end-anchored, sibling-centered
const _cCart = ConstraintId('cCart'); // "Add to Cart" — pinned to card bottom

// ── Filter bar chain IDs ──────────────────────────────────────────────────────
const _fAll = ConstraintId('fAll');
const _fElec = ConstraintId('fElec');
const _fFash = ConstraintId('fFash');
const _fSport = ConstraintId('fSport');
const _fHome = ConstraintId('fHome');

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  int _selectedFilter = 0;
  final Set<String> _favorites = {};

  static const _filters = ['All', 'Electronics', 'Fashion', 'Sports', 'Home'];
  static const _filterIds = [_fAll, _fElec, _fFash, _fSport, _fHome];

  List<ProductModel> get _filtered {
    if (_selectedFilter == 0) return products;
    final cat = _filters[_selectedFilter];
    return products.where((p) => p.category == cat).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop'),
        backgroundColor: theme.colorScheme.inversePrimary,
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          IconButton(
              icon: const Icon(Icons.shopping_cart_outlined), onPressed: () {}),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildFilterBar(theme),
          _buildResultBar(theme),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.58,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: _filtered.length,
              itemBuilder: (context, i) => _buildCard(context, _filtered[i]),
            ),
          ),
        ],
      ),
    );
  }

  // ── Filter bar ─────────────────────────────────────────────────────────────
  // Uses horizontal spread chain so chips are evenly distributed across the bar.
  Widget _buildFilterBar(ThemeData theme) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
            bottom: BorderSide(color: Colors.grey.shade200, width: 1)),
      ),
      child: ConstraintLayout(
        children: [
          ...chainItems(
            axis: Axis.horizontal,
            style: ChainStyle.spread,
            startAnchor: parent,
            endAnchor: parent,
            topAnchor: parent,
            bottomAnchor: parent,
            ids: _filterIds,
            children: List.generate(_filters.length, (i) {
              final selected = _selectedFilter == i;
              return GestureDetector(
                onTap: () => setState(() => _selectedFilter = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: selected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _filters[i],
                    style: TextStyle(
                      color: selected
                          ? Colors.white
                          : theme.colorScheme.onSurface,
                      fontWeight:
                          selected ? FontWeight.w600 : FontWeight.normal,
                      fontSize: 13,
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildResultBar(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 4, 4),
      child: Row(
        children: [
          Text(
            '${_filtered.length} products',
            style:
                theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.tune, size: 18),
            tooltip: 'Filter',
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.sort, size: 18),
            tooltip: 'Sort',
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  // ── Product card ─────────────────────────────────────────────────────────────
  // Demonstrates:
  //   — Horizontal guideline at 42% for image/content split
  //   — matchConstraint width for image and name
  //   — zIndex=10 for discount badge and category tag overlapping image
  //   — startToEnd, topToTop+bottomToBottom for sibling vertical centering
  //   — bottomToBottom: parent pinning cart button to card bottom
  Widget _buildCard(BuildContext context, ProductModel p) {
    final theme = Theme.of(context);
    final isFav = _favorites.contains(p.id);

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ProductDetailPage(product: p)),
      ),
      child: Card(
        elevation: 2,
        clipBehavior: Clip.antiAlias,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ConstraintLayout(
          children: [
            // ── Horizontal guideline: image zone (top 42%) / content zone ──
            Guideline(id: _cHG, orientation: Axis.horizontal, fraction: 0.42),

            // ── Product image (full width, fills to guideline) ────────────
            ConstraintItem(
              id: _cImg,
              topToTop: parent,
              startToStart: parent,
              endToEnd: parent,
              bottomToTop: _cHG,
              width: ConstraintDimension.matchConstraint,
              height: ConstraintDimension.matchConstraint,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      p.bgColor,
                      p.accentColor.withValues(alpha: 0.35),
                    ],
                  ),
                ),
                child: Icon(p.icon,
                    size: 52, color: p.accentColor.withValues(alpha: 0.65)),
              ),
            ),

            // ── Discount badge — top-right of image, zIndex=10 ───────────
            ConstraintItem(
              id: _cDisc,
              topToTop: parent,
              endToEnd: parent,
              marginTop: 8,
              marginEnd: 8,
              zIndex: 10,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.redAccent,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '-${p.discountPercent}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            // ── Category tag — bottom-left of image, zIndex=10 ───────────
            ConstraintItem(
              id: _cCat,
              bottomToTop: _cHG,
              startToStart: parent,
              marginBottom: 6,
              marginStart: 8,
              zIndex: 10,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: p.accentColor.withValues(alpha: 0.88),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  p.category,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w600),
                ),
              ),
            ),

            // ── Product name — matchConstraint width below guideline ───────
            ConstraintItem(
              id: _cName,
              topToBottom: _cHG,
              startToStart: parent,
              endToEnd: parent,
              marginTop: 8,
              marginStart: 10,
              marginEnd: 10,
              width: ConstraintDimension.matchConstraint,
              child: Text(
                p.name,
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w600, height: 1.3),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // ── Rating stars ──────────────────────────────────────────────
            ConstraintItem(
              id: _cRating,
              topToBottom: _cName,
              startToStart: parent,
              marginTop: 6,
              marginStart: 10,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(5, (i) {
                  return Icon(
                    i < p.rating.floor()
                        ? Icons.star
                        : (i < p.rating ? Icons.star_half : Icons.star_border),
                    color: Colors.amber,
                    size: 12,
                  );
                }),
              ),
            ),

            // ── Rating label — vertically centered with stars ─────────────
            ConstraintItem(
              id: _cRatingLbl,
              topToTop: _cRating,
              bottomToBottom: _cRating,
              startToEnd: _cRating,
              marginStart: 4,
              child: Text(
                '${p.rating} (${_fmtCount(p.reviewCount)})',
                style: TextStyle(color: Colors.grey[500], fontSize: 10),
              ),
            ),

            // ── New price ─────────────────────────────────────────────────
            ConstraintItem(
              id: _cPNew,
              topToBottom: _cRating,
              startToStart: parent,
              marginTop: 6,
              marginStart: 10,
              child: Text(
                '\$${p.price.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),

            // ── Old price — vertically centered with new price ────────────
            ConstraintItem(
              id: _cPOld,
              topToTop: _cPNew,
              bottomToBottom: _cPNew,
              startToEnd: _cPNew,
              marginStart: 6,
              child: Text(
                '\$${p.originalPrice.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[400],
                  decoration: TextDecoration.lineThrough,
                  decorationColor: Colors.grey[400],
                ),
              ),
            ),

            // ── Wishlist — end-aligned, vertically centered with price ─────
            ConstraintItem(
              id: _cWish,
              topToTop: _cPNew,
              bottomToBottom: _cPNew,
              endToEnd: parent,
              marginEnd: 6,
              child: GestureDetector(
                onTap: () => setState(() {
                  if (isFav) {
                    _favorites.remove(p.id);
                  } else {
                    _favorites.add(p.id);
                  }
                }),
                child: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? Colors.redAccent : Colors.grey[400],
                  size: 18,
                ),
              ),
            ),

            // ── Add to Cart — pinned to card bottom (bottomToBottom: parent)
            // This works because the GridView cell gives bounded constraints.
            ConstraintItem(
              id: _cCart,
              bottomToBottom: parent,
              startToStart: parent,
              endToEnd: parent,
              marginBottom: 8,
              marginStart: 10,
              marginEnd: 10,
              width: ConstraintDimension.matchConstraint,
              child: SizedBox(
                height: 32,
                child: FilledButton(
                  onPressed: () {},
                  style: FilledButton.styleFrom(
                    padding: EdgeInsets.zero,
                    backgroundColor: p.accentColor,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Add to Cart',
                      style: TextStyle(fontSize: 11)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _fmtCount(int n) =>
      n >= 1000 ? '${(n / 1000).toStringAsFixed(1)}k' : '$n';
}
