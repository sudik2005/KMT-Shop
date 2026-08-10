import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/cart_provider.dart';
import '../providers/product_provider.dart';
import '../widgets/liquid_glass_container.dart';
import '../widgets/liquid_toast.dart';
import '../widgets/state_widgets.dart';
import 'product_detail_screen.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  final List<String> _recentSearches = const [
    'Fjallraven',
    'Cotton Jacket',
    'Mens Casual',
    'Solid Gold',
    'SanDisk',
    'SSD',
  ];

  @override
  void initState() {
    super.initState();
    _searchController.text = ref.read(searchQueryProvider);
    _searchController.addListener(() {
      ref.read(searchQueryProvider.notifier).state = _searchController.text;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _selectCategory(String category) {
    ref.read(selectedCategoryProvider.notifier).state = category;
    ref.read(productListProvider.notifier).loadProducts(category);
  }

  void _clearCategoryFilter() {
    ref.read(selectedCategoryProvider.notifier).state = 'All';
    ref.read(productListProvider.notifier).loadProducts('All');
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchQueryProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final visibleProductsAsync = ref.watch(visibleProductsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);

    final isSearchingOrFiltering = query.isNotEmpty || selectedCategory != 'All';

    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(-1.0, -1.0),
          radius: 1.6,
          colors: [
            Color(0xFF0F0F16),
            Color(0xFF14141E),
            Color(0xFF0A0A0D),
          ],
          stops: [0.0, 0.5, 1.0],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text(
            'Search & Explore',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search Input Glass Well Bar
              LiquidGlassContainer(
                borderRadius: 30,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search_rounded,
                      color: Color(0xFFD4AF37),
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Search products by title or brand...',
                          hintStyle: TextStyle(
                            color: Color(0xFF8C8C9A),
                            fontSize: 14,
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    if (query.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          _searchController.clear();
                          ref.read(searchQueryProvider.notifier).state = '';
                        },
                        child: const Icon(
                          Icons.close_rounded,
                          color: Color(0xFF8C8C9A),
                          size: 20,
                        ),
                      ),
                  ],
                ),
              ),

              // Active Category Badge Filter Header if selected
              if (selectedCategory != 'All') ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text(
                      'Filtered by: ',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF9E9EA8),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    LiquidGlassContainer(
                      borderRadius: 16,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      color: const Color(0xFFD4AF37).withOpacity(0.18),
                      border: Border.all(
                        color: const Color(0xFFD4AF37).withOpacity(0.5),
                        width: 1.0,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            selectedCategory.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFD4AF37),
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: _clearCategoryFilter,
                            child: const Icon(
                              Icons.close_rounded,
                              size: 14,
                              color: Color(0xFFD4AF37),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 20),

              // Default Discovery View (when query is empty and no category filter)
              if (!isSearchingOrFiltering) ...[
                // Recent Searches Section
                const Text(
                  'Recent Searches',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _recentSearches.map((term) {
                    return LiquidGlassContainer(
                      borderRadius: 20,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      onTap: () {
                        _searchController.text = term;
                        ref.read(searchQueryProvider.notifier).state = term;
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.history_rounded,
                            size: 14,
                            color: Color(0xFFD4AF37),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            term,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 28),

                // Trending Categories 2x2 Bento Grid
                const Text(
                  'Trending Categories',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 14),

                categoriesAsync.when(
                  data: (categories) {
                    final actualCategories =
                        categories.where((c) => c != 'All').toList();

                    return GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        ...actualCategories.map((cat) {
                          return LiquidGlassContainer(
                            borderRadius: 24,
                            padding: const EdgeInsets.all(12),
                            onTap: () => _selectCategory(cat),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF22222E),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.2)),
                                    ),
                                    child: Center(
                                      child: Icon(
                                        _getCategoryIcon(cat),
                                        size: 42,
                                        color: const Color(0xFFD4AF37),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        cat.toUpperCase(),
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Container(
                                      width: 26,
                                      height: 26,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF22222E),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 14,
                                        color: Color(0xFFD4AF37),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }),
                        // View All Category Card
                        LiquidGlassContainer(
                          borderRadius: 24,
                          padding: const EdgeInsets.all(12),
                          onTap: () => _selectCategory('All'),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFD4AF37).withOpacity(0.18),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.4)),
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.grid_view_rounded,
                                      size: 42,
                                      color: Color(0xFFD4AF37),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'VIEW ALL',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Container(
                                    width: 26,
                                    height: 26,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF22222E),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 14,
                                      color: Color(0xFFD4AF37),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                  loading: () =>
                      const LoadingView(message: 'Loading categories...'),
                  error: (err, stack) => const SizedBox(),
                ),
              ] else ...[
                // Search & Category Results List View
                visibleProductsAsync.when(
                  data: (products) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              query.isNotEmpty
                                  ? 'SEARCH RESULTS'
                                  : 'CATEGORY PRODUCTS',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF9E9EA8),
                                letterSpacing: 1.2,
                              ),
                            ),
                            Text(
                              '${products.length} found',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFD4AF37),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (products.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 32),
                            child: Center(
                              child: Column(
                                children: [
                                  const Icon(
                                    Icons.search_off_rounded,
                                    size: 48,
                                    color: Color(0xFF9E9EA8),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    query.isNotEmpty
                                        ? 'No products matching "$query"'
                                        : 'No products in this category',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: products.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final product = products[index];

                              return LiquidGlassContainer(
                                borderRadius: 20,
                                padding: const EdgeInsets.all(10),
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => ProductDetailScreen(
                                        productId: product.id,
                                        fallbackProduct: product,
                                      ),
                                    ),
                                  );
                                },
                                child: Row(
                                  children: [
                                    Container(
                                      width: 64,
                                      height: 64,
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF22222E),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.2)),
                                      ),
                                      child: CachedNetworkImage(
                                        imageUrl: product.image,
                                        fit: BoxFit.contain,
                                        errorWidget: (_, __, ___) =>
                                            const Icon(Icons.broken_image_rounded, color: Color(0xFF8C8C9A)),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            product.title,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            product.category.toUpperCase(),
                                            style: const TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFFD4AF37),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '\$${product.price.toStringAsFixed(2)}',
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w900,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Add to Cart Button
                                    GestureDetector(
                                      onTap: () {
                                        ref
                                            .read(cartProvider.notifier)
                                            .addProduct(product);

                                        LiquidToast.show(
                                          context,
                                          title: 'ADDED TO CART',
                                          message: product.title,
                                        );
                                      },
                                      child: Container(
                                        width: 38,
                                        height: 38,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFD4AF37),
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFFD4AF37)
                                                  .withOpacity(0.4),
                                              blurRadius: 8,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: const Icon(
                                          Icons.add_shopping_cart_rounded,
                                          color: Color(0xFF0F0F14),
                                          size: 18,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                      ],
                    );
                  },
                  loading: () =>
                      const LoadingView(message: 'Searching products...'),
                  error: (err, stack) => ErrorView(
                    errorMessage: err.toString(),
                    onRetry: () => ref.invalidate(visibleProductsProvider),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'electronics':
        return Icons.devices_rounded;
      case 'jewelery':
        return Icons.diamond_rounded;
      case "men's clothing":
        return Icons.checkroom_rounded;
      case "women's clothing":
        return Icons.checkroom_rounded;
      default:
        return Icons.grid_view_rounded;
    }
  }
}
