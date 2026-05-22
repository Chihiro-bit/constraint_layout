import 'package:flutter/material.dart';
import 'package:constraint_layout/constraint_layout.dart';
import 'product_data.dart';

// ── Hero section IDs ──────────────────────────────────────────────────────────
const _hBg = ConstraintId('hBg');
const _hBack = ConstraintId('hBack');
const _hWish = ConstraintId('hWish');
const _hShare = ConstraintId('hShare'); // left of _hWish, sibling-centered
const _hCat = ConstraintId('hCat'); // category badge bottom-left, zIndex=10
const _hDisc = ConstraintId('hDisc'); // discount badge bottom-right, zIndex=10

// ── Gallery dots IDs ──────────────────────────────────────────────────────────
const _dotsRow = ConstraintId('dotsRow'); // centered Row containing dots

// ── Info section IDs ──────────────────────────────────────────────────────────
const _iBrand = ConstraintId('iBrand');
const _iActions = ConstraintId('iActions'); // share + wish row (end-anchored)
const _iName = ConstraintId('iName');
const _iStock = ConstraintId('iStock');
const _iSkuCode = ConstraintId('iSkuCode');

// ── Rating section IDs ────────────────────────────────────────────────────────
const _rtStars = ConstraintId('rtStars');
const _rtVal = ConstraintId('rtVal');
const _rtCount = ConstraintId('rtCount');
const _rtDiv = ConstraintId('rtDiv'); // thin vertical divider
const _rtSold = ConstraintId('rtSold');
const _rtArrow = ConstraintId('rtArrow');

// ── Color section IDs ─────────────────────────────────────────────────────────
const _colVG = ConstraintId('colVG'); // vertical guideline at 22%
const _colLbl = ConstraintId('colLbl');
// Color chip chain IDs (supports up to 5 colors)
const _colIds = [
  ConstraintId('colC0'), ConstraintId('colC1'), ConstraintId('colC2'),
  ConstraintId('colC3'), ConstraintId('colC4'),
];

// ── Size section IDs ──────────────────────────────────────────────────────────
const _szVG = ConstraintId('szVG'); // vertical guideline at 22%
const _szLbl = ConstraintId('szLbl');
// Size chip chain IDs (supports up to 6 sizes)
const _szIds = [
  ConstraintId('szS0'), ConstraintId('szS1'), ConstraintId('szS2'),
  ConstraintId('szS3'), ConstraintId('szS4'), ConstraintId('szS5'),
];

// ── Price section IDs ─────────────────────────────────────────────────────────
const _prVG = ConstraintId('prVG'); // vertical guideline at 28%
const _prLbl = ConstraintId('prLbl');
const _prVal = ConstraintId('prVal');
const _prWasLbl = ConstraintId('prWasLbl');
const _prOrig = ConstraintId('prOrig');
const _prDisc = ConstraintId('prDisc'); // discount badge right of old price

// ── Description section IDs ───────────────────────────────────────────────────
const _descTitle = ConstraintId('descTitle');
const _descText = ConstraintId('descText');

// ── Specs section IDs ─────────────────────────────────────────────────────────
const _spVG = ConstraintId('spVG'); // vertical guideline at 38%
const _spTitle = ConstraintId('spTitle');

// ── Bottom action bar IDs ─────────────────────────────────────────────────────
const _abDiv = ConstraintId('abDiv'); // top divider line
const _abQty = ConstraintId('abQty'); // quantity control widget
const _abCart = ConstraintId('abCart'); // "Add to Cart" fills gap
const _abBuy = ConstraintId('abBuy'); // "Buy Now" pinned to end, fixed width

class ProductDetailPage extends StatefulWidget {
  const ProductDetailPage({super.key, required this.product});
  final ProductModel product;

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  int _selectedImg = 0;
  int _selectedColor = 0;
  int _selectedSize = 0;
  bool _isFavorite = false;
  int _quantity = 1;

  ProductModel get p => widget.product;

  @override
  Widget build(BuildContext context) {
    final specCount = p.specs.length;
    final specSectionHeight = specCount * 44.0 + 72;

    return Scaffold(
      bottomNavigationBar: _buildActionBar(),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeroSection(),
            _buildGalleryDots(),
            _buildInfoSection(),
            const Divider(height: 1, thickness: 1),
            _buildRatingSection(),
            const Divider(height: 1, thickness: 1),
            if (p.colors.isNotEmpty) _buildColorSection(),
            if (p.sizes.isNotEmpty) _buildSizeSection(),
            const Divider(height: 1, thickness: 1),
            _buildPriceSection(),
            const Divider(height: 1, thickness: 1),
            _buildDescSection(),
            const Divider(height: 1, thickness: 1),
            _buildSpecsSection(specSectionHeight),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  // ── Hero section ─────────────────────────────────────────────────────────────
  // Demonstrates: zIndex overlays on a fill widget, sibling vertical centering,
  // endToStart for side-by-side icon buttons.
  Widget _buildHeroSection() {
    return SizedBox(
      height: 280,
      child: ConstraintLayout(
        children: [
          // ── Full-bleed gradient background ───────────────────────────────
          ConstraintItem(
            id: _hBg,
            topToTop: parent,
            startToStart: parent,
            endToEnd: parent,
            bottomToBottom: parent,
            width: ConstraintDimension.matchConstraint,
            height: ConstraintDimension.matchConstraint,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    p.bgColor,
                    p.accentColor.withValues(alpha: 0.55),
                  ],
                ),
              ),
              child: Icon(p.icon,
                  size: 130, color: p.accentColor.withValues(alpha: 0.55)),
            ),
          ),

          // ── Back button — top-left, clears status bar ─────────────────
          ConstraintItem(
            id: _hBack,
            topToTop: parent,
            startToStart: parent,
            marginTop: 48,
            marginStart: 8,
            zIndex: 10,
            child: _circleIconBtn(Icons.arrow_back,
                () => Navigator.pop(context)),
          ),

          // ── Wishlist — top-right ──────────────────────────────────────
          ConstraintItem(
            id: _hWish,
            topToTop: parent,
            endToEnd: parent,
            marginTop: 48,
            marginEnd: 8,
            zIndex: 10,
            child: _circleIconBtn(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              () => setState(() => _isFavorite = !_isFavorite),
              color: _isFavorite ? Colors.redAccent : Colors.white,
            ),
          ),

          // ── Share — vertically centered with wishlist, placed to its left
          ConstraintItem(
            id: _hShare,
            topToTop: _hWish,
            bottomToBottom: _hWish,
            endToStart: _hWish,
            zIndex: 10,
            child: _circleIconBtn(Icons.share_outlined, () {}),
          ),

          // ── Category badge — bottom-left ──────────────────────────────
          ConstraintItem(
            id: _hCat,
            bottomToBottom: parent,
            startToStart: parent,
            marginBottom: 16,
            marginStart: 16,
            zIndex: 10,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                p.category,
                style: TextStyle(
                  color: p.accentColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          // ── Discount badge — bottom-right ──────────────────────────────
          ConstraintItem(
            id: _hDisc,
            bottomToBottom: parent,
            endToEnd: parent,
            marginBottom: 16,
            marginEnd: 16,
            zIndex: 10,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.redAccent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '-${p.discountPercent}% OFF',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Gallery dots ─────────────────────────────────────────────────────────────
  // Demonstrates: topToTop+bottomToBottom+startToStart+endToEnd = centered item.
  Widget _buildGalleryDots() {
    return Container(
      height: 44,
      color: Colors.white,
      child: ConstraintLayout(
        children: [
          ConstraintItem(
            id: _dotsRow,
            topToTop: parent,
            bottomToBottom: parent,
            startToStart: parent,
            endToEnd: parent,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(4, (i) {
                final sel = i == _selectedImg;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedImg = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: sel ? 20 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: sel ? p.accentColor : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  // ── Info section ─────────────────────────────────────────────────────────────
  // Demonstrates: endToStart + sibling centering, matchConstraint width,
  // topToTop+bottomToBottom for SKU code right-aligning to same row as Stock.
  Widget _buildInfoSection() {
    return SizedBox(
      height: 148,
      child: Container(
        color: Colors.white,
        child: ConstraintLayout(
          children: [
            // Brand name
            ConstraintItem(
              id: _iBrand,
              topToTop: parent,
              startToStart: parent,
              marginTop: 16,
              marginStart: 16,
              child: Text(
                p.brand,
                style: TextStyle(
                    color: p.accentColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5),
              ),
            ),

            // Action buttons (share + wish) — end-anchored, same row as brand
            ConstraintItem(
              id: _iActions,
              topToTop: _iBrand,
              bottomToBottom: _iBrand,
              endToEnd: parent,
              marginEnd: 4,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.share_outlined, size: 20),
                    onPressed: () {},
                    color: Colors.grey[500],
                    visualDensity: VisualDensity.compact,
                  ),
                  IconButton(
                    icon: Icon(
                      _isFavorite ? Icons.favorite : Icons.favorite_border,
                      size: 20,
                    ),
                    onPressed: () =>
                        setState(() => _isFavorite = !_isFavorite),
                    color:
                        _isFavorite ? Colors.redAccent : Colors.grey[500],
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ),

            // Product name — matchConstraint width, ends before action buttons
            ConstraintItem(
              id: _iName,
              topToBottom: _iBrand,
              startToStart: parent,
              endToStart: _iActions,
              marginTop: 6,
              marginStart: 16,
              marginEnd: 4,
              width: ConstraintDimension.matchConstraint,
              child: Text(
                p.name,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold, height: 1.25),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // In-stock badge
            ConstraintItem(
              id: _iStock,
              topToBottom: _iName,
              startToStart: parent,
              marginTop: 10,
              marginStart: 16,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, size: 7, color: Colors.green.shade600),
                    const SizedBox(width: 5),
                    Text(
                      'In Stock',
                      style: TextStyle(
                          color: Colors.green.shade700,
                          fontSize: 11,
                          fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ),

            // SKU code — vertically centered with Stock badge, end-aligned
            ConstraintItem(
              id: _iSkuCode,
              topToTop: _iStock,
              bottomToBottom: _iStock,
              endToEnd: parent,
              marginEnd: 16,
              child: Text(
                'SKU: ${p.id.toUpperCase()}',
                style: TextStyle(color: Colors.grey[500], fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Rating section ────────────────────────────────────────────────────────────
  // Demonstrates: multiple sibling-centered items (topToTop+bottomToBottom chain),
  // a thin matchConstraint-height vertical divider, and end-anchored arrow.
  Widget _buildRatingSection() {
    return SizedBox(
      height: 56,
      child: Container(
        color: Colors.white,
        child: ConstraintLayout(
          children: [
            // Stars
            ConstraintItem(
              id: _rtStars,
              topToTop: parent,
              bottomToBottom: parent,
              startToStart: parent,
              marginStart: 16,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(5, (i) => Icon(
                  i < p.rating.floor()
                      ? Icons.star
                      : (i < p.rating ? Icons.star_half : Icons.star_border),
                  color: Colors.amber,
                  size: 16,
                )),
              ),
            ),

            // Rating value — vertically centered with stars
            ConstraintItem(
              id: _rtVal,
              topToTop: _rtStars,
              bottomToBottom: _rtStars,
              startToEnd: _rtStars,
              marginStart: 6,
              child: Text(
                '${p.rating}',
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),

            // Review count — vertically centered with stars
            ConstraintItem(
              id: _rtCount,
              topToTop: _rtStars,
              bottomToBottom: _rtStars,
              startToEnd: _rtVal,
              marginStart: 4,
              child: Text(
                '(${_fmtCount(p.reviewCount)} reviews)',
                style: TextStyle(color: Colors.grey[500], fontSize: 12),
              ),
            ),

            // Thin vertical divider — matchConstraint height between margins
            ConstraintItem(
              id: _rtDiv,
              topToTop: parent,
              bottomToBottom: parent,
              startToEnd: _rtCount,
              marginTop: 14,
              marginBottom: 14,
              marginStart: 14,
              width: const ConstraintDimension.fixed(1),
              height: ConstraintDimension.matchConstraint,
              child: Container(color: Colors.grey.shade300),
            ),

            // Sold count — vertically centered, starts after divider
            ConstraintItem(
              id: _rtSold,
              topToTop: _rtStars,
              bottomToBottom: _rtStars,
              startToEnd: _rtDiv,
              marginStart: 14,
              child: Text(
                '${_fmtCount(p.soldCount)} sold',
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ),

            // Chevron — end-anchored, vertically centered
            ConstraintItem(
              id: _rtArrow,
              topToTop: _rtStars,
              bottomToBottom: _rtStars,
              endToEnd: parent,
              marginEnd: 8,
              child: Icon(Icons.chevron_right, color: Colors.grey[400]),
            ),
          ],
        ),
      ),
    );
  }

  // ── Color selection ───────────────────────────────────────────────────────────
  // Demonstrates: vertical guideline splitting label / chip area,
  // packed chain of color circles starting from the guideline position.
  Widget _buildColorSection() {
    final count = p.colors.length;
    final ids = _colIds.sublist(0, count);

    return Container(
      height: 72,
      color: Colors.white,
      child: ConstraintLayout(
        children: [
          // Vertical guideline at 22%
          Guideline(id: _colVG, orientation: Axis.vertical, fraction: 0.22),

          // "Color" label — right-aligned to guideline, vertically centered
          ConstraintItem(
            id: _colLbl,
            topToTop: parent,
            bottomToBottom: parent,
            endToEnd: _colVG,
            marginEnd: 14,
            child: Text(
              'Color',
              style: TextStyle(
                  color: Colors.grey[700],
                  fontSize: 14,
                  fontWeight: FontWeight.w500),
            ),
          ),

          // Color circles — packed chain starting from guideline
          ...chainItems(
            axis: Axis.horizontal,
            style: ChainStyle.packed,
            startAnchor: _colVG,
            topAnchor: parent,
            bottomAnchor: parent,
            itemMargin: 10,
            ids: ids,
            children: List.generate(count, (i) {
              final sel = i == _selectedColor;
              return GestureDetector(
                onTap: () => setState(() => _selectedColor = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: p.colors[i],
                    shape: BoxShape.circle,
                    border: Border.all(
                      color:
                          sel ? Colors.black87 : Colors.transparent,
                      width: 2.5,
                    ),
                    boxShadow: sel
                        ? [
                            BoxShadow(
                              color: p.colors[i].withValues(alpha: 0.45),
                              blurRadius: 8,
                              spreadRadius: 2,
                            )
                          ]
                        : null,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ── Size selection ────────────────────────────────────────────────────────────
  // Demonstrates: vertical guideline + spread chain distributing size chips
  // evenly between the guideline and the right edge of the parent.
  Widget _buildSizeSection() {
    final sizes = p.sizes;
    final count = sizes.length;
    final ids = _szIds.sublist(0, count);

    return Container(
      height: 72,
      color: Colors.white,
      child: ConstraintLayout(
        children: [
          // Vertical guideline at 22%
          Guideline(id: _szVG, orientation: Axis.vertical, fraction: 0.22),

          // "Size" label — right-aligned to guideline, vertically centered
          ConstraintItem(
            id: _szLbl,
            topToTop: parent,
            bottomToBottom: parent,
            endToEnd: _szVG,
            marginEnd: 14,
            child: Text(
              'Size',
              style: TextStyle(
                  color: Colors.grey[700],
                  fontSize: 14,
                  fontWeight: FontWeight.w500),
            ),
          ),

          // Size chips — spread chain between guideline and parent end
          ...chainItems(
            axis: Axis.horizontal,
            style: ChainStyle.spread,
            startAnchor: _szVG,
            endAnchor: parent,
            topAnchor: parent,
            bottomAnchor: parent,
            ids: ids,
            children: List.generate(count, (i) {
              final sel = i == _selectedSize;
              return GestureDetector(
                onTap: () => setState(() => _selectedSize = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 34,
                  height: 30,
                  decoration: BoxDecoration(
                    color: sel ? p.accentColor : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: sel ? p.accentColor : Colors.grey.shade300,
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      sizes[i],
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: sel ? Colors.white : Colors.grey[700],
                      ),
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

  // ── Price section ─────────────────────────────────────────────────────────────
  // Demonstrates: vertical guideline aligning label column / value column,
  // sibling topToTop+bottomToBottom for the strikethrough + badge same row.
  Widget _buildPriceSection() {
    return SizedBox(
      height: 104,
      child: Container(
        color: Colors.white,
        child: ConstraintLayout(
          children: [
            // Vertical guideline at 28% — splits "Price/Was" labels from values
            Guideline(id: _prVG, orientation: Axis.vertical, fraction: 0.28),

            // "Price" label — right-aligned to guideline
            ConstraintItem(
              id: _prLbl,
              topToTop: parent,
              endToEnd: _prVG,
              marginTop: 22,
              marginEnd: 14,
              child: Text('Price',
                  style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 13,
                      fontWeight: FontWeight.w500)),
            ),

            // Sale price value — starts after guideline, same row as label
            ConstraintItem(
              id: _prVal,
              topToTop: _prLbl,
              startToEnd: _prVG,
              marginStart: 14,
              child: Text(
                '\$${p.price.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: p.accentColor,
                ),
              ),
            ),

            // "Was" label — below "Price" label, right-aligned to guideline
            ConstraintItem(
              id: _prWasLbl,
              topToBottom: _prLbl,
              endToEnd: _prVG,
              marginTop: 6,
              marginEnd: 14,
              child: Text('Was',
                  style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 13,
                      fontWeight: FontWeight.w500)),
            ),

            // Original price — strikethrough, starts after guideline
            ConstraintItem(
              id: _prOrig,
              topToTop: _prWasLbl,
              bottomToBottom: _prWasLbl,
              startToEnd: _prVG,
              marginStart: 14,
              child: Text(
                '\$${p.originalPrice.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey[400],
                  decoration: TextDecoration.lineThrough,
                  decorationColor: Colors.grey[400],
                ),
              ),
            ),

            // Discount badge — vertically centered with original price, after it
            ConstraintItem(
              id: _prDisc,
              topToTop: _prOrig,
              bottomToBottom: _prOrig,
              startToEnd: _prOrig,
              marginStart: 10,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Text(
                  '-${p.discountPercent}% OFF',
                  style: TextStyle(
                    color: Colors.red.shade700,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Description section ───────────────────────────────────────────────────────
  // Demonstrates: matchConstraint width text body below an anchored section title.
  Widget _buildDescSection() {
    return SizedBox(
      height: 180,
      child: Container(
        color: Colors.white,
        child: ConstraintLayout(
          children: [
            ConstraintItem(
              id: _descTitle,
              topToTop: parent,
              startToStart: parent,
              marginTop: 16,
              marginStart: 16,
              child: Text(
                'Description',
                style: const TextStyle(
                    fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
            ConstraintItem(
              id: _descText,
              topToBottom: _descTitle,
              startToStart: parent,
              endToEnd: parent,
              marginTop: 10,
              marginStart: 16,
              marginEnd: 16,
              width: ConstraintDimension.matchConstraint,
              child: Text(
                p.description,
                style: TextStyle(
                    color: Colors.grey[700], fontSize: 13, height: 1.6),
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Specs section ──────────────────────────────────────────────────────────────
  // Demonstrates: vertical guideline at 38% aligning spec-name / spec-value
  // columns. Dynamically generated spec rows anchor each row below the previous.
  Widget _buildSpecsSection(double height) {
    final entries = p.specs.entries.toList();

    return SizedBox(
      height: height,
      child: Container(
        color: Colors.white,
        child: ConstraintLayout(
          children: [
            Guideline(id: _spVG, orientation: Axis.vertical, fraction: 0.38),

            // Section title
            ConstraintItem(
              id: _spTitle,
              topToTop: parent,
              startToStart: parent,
              marginTop: 16,
              marginStart: 16,
              child: const Text(
                'Specifications',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),

            // Spec rows — each pair anchors below the previous label
            ..._buildSpecRows(entries),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildSpecRows(List<MapEntry<String, String>> entries) {
    final items = <Widget>[];
    for (var i = 0; i < entries.length; i++) {
      final labelId = ConstraintId('spL$i');
      final valueId = ConstraintId('spV$i');
      final topAnchor =
          i == 0 ? _spTitle : ConstraintId('spL${i - 1}');
      final rowBg = i.isEven ? Colors.grey.shade50 : Colors.white;

      items.addAll([
        // Spec name — matchConstraint in left zone, right-aligned text
        ConstraintItem(
          id: labelId,
          topToBottom: topAnchor,
          startToStart: parent,
          endToEnd: _spVG,
          marginTop: i == 0 ? 8 : 0,
          width: ConstraintDimension.matchConstraint,
          height: const ConstraintDimension.fixed(44),
          child: Container(
            color: rowBg,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.centerRight,
            child: Text(
              entries[i].key,
              style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 13,
                  fontWeight: FontWeight.w500),
            ),
          ),
        ),

        // Spec value — matchConstraint in right zone, left-aligned text,
        // topToTop+bottomToBottom with label row for same-height alignment.
        ConstraintItem(
          id: valueId,
          topToTop: labelId,
          bottomToBottom: labelId,
          startToEnd: _spVG,
          endToEnd: parent,
          width: ConstraintDimension.matchConstraint,
          height: ConstraintDimension.matchConstraint,
          child: Container(
            color: rowBg,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.centerLeft,
            child: Text(
              entries[i].value,
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ]);
    }
    return items;
  }

  // ── Bottom action bar ─────────────────────────────────────────────────────────
  // Demonstrates: startToEnd + endToStart with matchConstraint to fill the gap
  // between a left-anchored quantity control and a right-anchored fixed-width
  // "Buy Now" button — a classic fluid middle-slot constraint.
  Widget _buildActionBar() {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, -2))
        ],
      ),
      child: ConstraintLayout(
        children: [
          // Top divider
          ConstraintItem(
            id: _abDiv,
            topToTop: parent,
            startToStart: parent,
            endToEnd: parent,
            width: ConstraintDimension.matchConstraint,
            child: Container(height: 1, color: Colors.grey.shade200),
          ),

          // Quantity control — left-anchored
          ConstraintItem(
            id: _abQty,
            topToTop: parent,
            bottomToBottom: parent,
            startToStart: parent,
            marginStart: 12,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _qtyBtn(Icons.remove_circle_outline, () {
                  if (_quantity > 1) setState(() => _quantity--);
                }),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: SizedBox(
                    width: 28,
                    child: Text(
                      '$_quantity',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                _qtyBtn(Icons.add_circle_outline, () {
                  setState(() => _quantity++);
                }),
              ],
            ),
          ),

          // "Add to Cart" — fills gap between qty control and Buy button
          ConstraintItem(
            id: _abCart,
            topToTop: parent,
            bottomToBottom: parent,
            startToEnd: _abQty,
            endToStart: _abBuy,
            marginStart: 10,
            marginEnd: 8,
            marginTop: 14,
            marginBottom: 14,
            width: ConstraintDimension.matchConstraint,
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: p.accentColor),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: Text('Add to Cart',
                  style: TextStyle(
                      color: p.accentColor, fontWeight: FontWeight.w600)),
            ),
          ),

          // "Buy Now" — fixed width, right-anchored
          ConstraintItem(
            id: _abBuy,
            topToTop: parent,
            bottomToBottom: parent,
            endToEnd: parent,
            marginEnd: 14,
            marginTop: 14,
            marginBottom: 14,
            width: const ConstraintDimension.fixed(110),
            child: FilledButton(
              onPressed: () {},
              style: FilledButton.styleFrom(
                backgroundColor: p.accentColor,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Buy Now',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────────

  Widget _circleIconBtn(IconData icon, VoidCallback onTap,
      {Color color = Colors.white}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.25),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 20),
      ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Icon(icon, size: 28, color: Colors.grey[700]),
    );
  }

  String _fmtCount(int n) =>
      n >= 1000 ? '${(n / 1000).toStringAsFixed(1)}k' : '$n';
}
