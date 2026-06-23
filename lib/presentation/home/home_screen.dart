import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../config/router/app_router.dart';
import '../../config/theme/app_colors.dart';
import '../../core/extensions/theme_extensions.dart';
import '../../core/models/product_args.dart';

// ─────────────────────────── Mock data ────────────────────────────────────────

class _BannerItem {
  final String tag, title, subtitle;
  final List<Color> gradient;
  const _BannerItem(this.tag, this.title, this.subtitle, this.gradient);
}

class _CategoryItem {
  final String name;
  final IconData icon;
  final Color color;
  const _CategoryItem(this.name, this.icon, this.color);
}

class _ProductItem {
  final String name;
  final double price;
  final double oldPrice;
  final double rating;
  final int reviews;
  final Color bg;
  final IconData icon;
  final String tag;
  final String category;
  const _ProductItem(
    this.name,
    this.price,
    this.oldPrice,
    this.rating,
    this.reviews,
    this.bg,
    this.icon,
    this.tag,
    this.category,
  );
}

const _banners = [
  _BannerItem('NEW SEASON', 'Summer\nCollection', 'Up to 40% off', [
    Color(0xFF1A1A1A),
    Color(0xFF0A0A0A),
  ]),
  _BannerItem('FLASH SALE', 'Up to\n50% Off', "Today only — don't miss it", [
    Color(0xFFFF6A00),
    Color(0xFFCC5000),
  ]),
  _BannerItem('TRENDING', 'Best\nSellers', 'Most loved by customers', [
    Color(0xFF2D2D2D),
    Color(0xFF1A1A1A),
  ]),
];

const _categories = [
  _CategoryItem('All', Icons.apps_rounded, AppColors.primary),
  _CategoryItem('Fashion', Icons.checkroom_outlined, Color(0xFF6C5CE7)),
  _CategoryItem('Electronics', Icons.devices_outlined, Color(0xFF00B894)),
  _CategoryItem('Home', Icons.home_outlined, Color(0xFFE17055)),
  _CategoryItem('Sports', Icons.sports_soccer, Color(0xFF0984E3)),
  _CategoryItem('Beauty', Icons.face_retouching_natural, Color(0xFFE84393)),
  _CategoryItem('Books', Icons.menu_book_outlined, Color(0xFFFDAA15)),
];

const _featured = [
  _ProductItem('Air Runners Pro', 89.99, 129.99, 4.8, 234,
      Color(0xFFF3F4F6), Icons.sports, 'Featured', 'Sports'),
  _ProductItem('Classic Watch', 199.00, 299.00, 4.9, 89,
      Color(0xFFF5F0EB), Icons.watch_outlined, 'Featured', 'Fashion'),
  _ProductItem('Leather Bag', 149.99, 199.99, 4.7, 156,
      Color(0xFFF0F4F0), Icons.shopping_bag_outlined, 'Sale', 'Fashion'),
  _ProductItem('Sunglasses', 59.99, 99.99, 4.6, 312,
      Color(0xFFF3F8FF), Icons.wb_sunny_outlined, 'Sale', 'Fashion'),
];

const _newArrivals = [
  _ProductItem('Denim Jacket', 79.99, 0, 4.5, 45,
      Color(0xFFEDE7F6), Icons.checkroom_outlined, 'New', 'Fashion'),
  _ProductItem('Wireless Buds', 129.00, 179.00, 4.8, 201,
      Color(0xFFE8F5E9), Icons.headset_outlined, 'New', 'Electronics'),
  _ProductItem('Yoga Mat', 39.99, 0, 4.4, 78,
      Color(0xFFFFF3E0), Icons.self_improvement, 'New', 'Sports'),
  _ProductItem('Coffee Maker', 89.00, 119.00, 4.7, 133,
      Color(0xFFE3F2FD), Icons.coffee_outlined, 'Sale', 'Home'),
];

// ─────────────────────────── Screen ───────────────────────────────────────────

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _pageCtrl = PageController();
  final _searchCtrl = TextEditingController();
  Timer? _autoplayTimer;

  int _bannerIdx = 0;
  int _selectedCategory = 0;
  String _searchQuery = '';

  List<_ProductItem> get _filteredFeatured => _filterProducts(_featured);
  List<_ProductItem> get _filteredNewArrivals => _filterProducts(_newArrivals);

  List<_ProductItem> _filterProducts(List<_ProductItem> list) {
    var result = list;
    if (_selectedCategory != 0) {
      final cat = _categories[_selectedCategory].name;
      result = result.where((p) => p.category == cat).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result.where((p) => p.name.toLowerCase().contains(q)).toList();
    }
    return result;
  }

  @override
  void initState() {
    super.initState();
    _autoplayTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      final next = (_bannerIdx + 1) % _banners.length;
      _pageCtrl.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _autoplayTimer?.cancel();
    _pageCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSearchBar(),
            const SizedBox(height: 16),
            _buildHeroBanner(),
            const SizedBox(height: 28),
            _buildCategories(),
            const SizedBox(height: 28),
            _buildSectionHeader('Featured', AppRoutes.products),
            const SizedBox(height: 14),
            _filteredFeatured.isEmpty
                ? _buildEmptyCategory()
                : _buildProductsHorizontal(_filteredFeatured),
            const SizedBox(height: 28),
            _buildSectionHeader('New Arrivals', AppRoutes.products),
            const SizedBox(height: 14),
            _filteredNewArrivals.isEmpty
                ? _buildEmptyCategory()
                : _buildProductsGrid(_filteredNewArrivals),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // ── App Bar ────────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      automaticallyImplyLeading: false,
      title: RichText(
        text: const TextSpan(
          children: [
            TextSpan(
              text: 'HA',
              style: TextStyle(
                color: AppColors.accent,
                fontSize: 22,
                fontWeight: FontWeight.w900,
                letterSpacing: 3,
              ),
            ),
            TextSpan(
              text: ' STORE',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 22,
                fontWeight: FontWeight.w300,
                letterSpacing: 3,
              ),
            ),
          ],
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          onPressed: () => context.push(AppRoutes.notifications),
        ),
        Stack(
          alignment: Alignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.shopping_cart_outlined),
              onPressed: () => context.go(AppRoutes.cart),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.accent,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  // ── Search Bar ─────────────────────────────────────────────────────────────

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        controller: _searchCtrl,
        onChanged: (v) => setState(() => _searchQuery = v),
        decoration: InputDecoration(
          hintText: 'Search products...',
          prefixIcon: const Icon(Icons.search, size: 20),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () {
                    _searchCtrl.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  // ── Hero Banner ────────────────────────────────────────────────────────────

  Widget _buildHeroBanner() {
    return Column(
      children: [
        SizedBox(
          height: 200,
          child: PageView.builder(
            controller: _pageCtrl,
            itemCount: _banners.length,
            onPageChanged: (i) => setState(() => _bannerIdx = i),
            itemBuilder: (_, i) => _BannerCard(banner: _banners[i]),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            _banners.length,
            (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: _bannerIdx == i ? 20 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: _bannerIdx == i ? AppColors.accent : context.borderColor,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Categories ─────────────────────────────────────────────────────────────

  Widget _buildCategories() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Categories', AppRoutes.categories),
        const SizedBox(height: 14),
        SizedBox(
          height: 88,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (_, i) {
              final c = _categories[i];
              final selected = _selectedCategory == i;
              return GestureDetector(
                onTap: () => setState(() => _selectedCategory = i),
                child: Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: selected
                            ? c.color
                            : c.color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        c.icon,
                        color: selected ? Colors.white : c.color,
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      c.name,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: selected
                            ? context.textPrimaryColor
                            : context.textSecondaryColor,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ── Section Header ─────────────────────────────────────────────────────────

  Widget _buildSectionHeader(String title, String route) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: context.textPrimaryColor,
            ),
          ),
          TextButton(
            onPressed: () => context.push(route),
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Row(
              children: [
                Text(
                  'See all',
                  style: TextStyle(color: AppColors.accent, fontSize: 13),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 11,
                  color: AppColors.accent,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Empty state ────────────────────────────────────────────────────────────

  Widget _buildEmptyCategory() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Center(
          child: Text(
            _searchQuery.isNotEmpty
                ? 'No products match "$_searchQuery"'
                : 'No products in this category',
            style: TextStyle(
                color: context.textSecondaryColor, fontSize: 13),
          ),
        ),
      );

  // ── Products Horizontal Scroll ─────────────────────────────────────────────

  Widget _buildProductsHorizontal(List<_ProductItem> products) {
    return SizedBox(
      height: 252,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, i) => _ProductCard(product: products[i]),
      ),
    );
  }

  // ── Products 2-column Grid ─────────────────────────────────────────────────

  Widget _buildProductsGrid(List<_ProductItem> products) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: products.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.72,
        ),
        itemBuilder: (_, i) =>
            _ProductCard(product: products[i], compact: true),
      ),
    );
  }
}

// ─────────────────────────── Sub-widgets ──────────────────────────────────────

class _BannerCard extends StatelessWidget {
  const _BannerCard({required this.banner});
  final _BannerItem banner;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: banner.gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -20,
            child: _DecorCircle(
              size: 130,
              color: Colors.white.withValues(alpha: 0.04),
            ),
          ),
          Positioned(
            right: 40,
            bottom: -30,
            child: _DecorCircle(
              size: 100,
              color: Colors.white.withValues(alpha: 0.06),
            ),
          ),
          Positioned(
            right: 20,
            top: 20,
            child: _DecorCircle(
              size: 70,
              color: AppColors.accent.withValues(alpha: 0.15),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    banner.tag,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  banner.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  banner.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () => context.push(AppRoutes.products),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'Shop Now',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DecorCircle extends StatelessWidget {
  const _DecorCircle({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _ProductCard extends StatefulWidget {
  const _ProductCard({required this.product, this.compact = false});
  final _ProductItem product;
  final bool compact;

  @override
  State<_ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<_ProductCard> {
  bool _wishlisted = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final hasDiscount = p.oldPrice > 0;
    final discountPct = hasDiscount
        ? ((p.oldPrice - p.price) / p.oldPrice * 100).round()
        : 0;

    return GestureDetector(
      onTap: () => context.push(
        AppRoutes.productDetail,
        extra: ProductArgs(
          name: p.name,
          price: p.price,
          oldPrice: p.oldPrice,
          rating: p.rating,
          reviews: p.reviews,
          bg: p.bg,
          icon: p.icon,
          tag: p.tag,
          category: p.category,
        ),
      ),
      child: Container(
        width: widget.compact ? null : 160,
        decoration: BoxDecoration(
          color: context.surfaceColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image area
            Expanded(
              flex: 5,
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: p.bg,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        p.icon,
                        size: 48,
                        color: context.textSecondaryColor.withValues(alpha: 0.4),
                      ),
                    ),
                  ),
                  if (hasDiscount)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '-$discountPct%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () => setState(() => _wishlisted = !_wishlisted),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: context.surfaceColor,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _wishlisted
                              ? Icons.favorite_rounded
                              : Icons.favorite_outline,
                          size: 16,
                          color: _wishlisted
                              ? AppColors.error
                              : context.textSecondaryColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Info area
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      p.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: context.textPrimaryColor,
                        height: 1.3,
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 13,
                          color: Color(0xFFFACC15),
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${p.rating}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          ' (${p.reviews})',
                          style: TextStyle(
                            fontSize: 11,
                            color: context.textSecondaryColor,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Text(
                          '\$${p.price.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                        if (hasDiscount) ...[
                          const SizedBox(width: 4),
                          Text(
                            '\$${p.oldPrice.toStringAsFixed(0)}',
                            style: TextStyle(
                              fontSize: 11,
                              color: context.textSecondaryColor,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
