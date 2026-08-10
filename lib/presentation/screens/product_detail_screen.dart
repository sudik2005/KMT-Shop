import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/product_model.dart';
import '../providers/cart_provider.dart';
import '../providers/product_provider.dart';
import '../widgets/liquid_glass_container.dart';
import '../widgets/liquid_toast.dart';
import '../widgets/quantity_selector.dart';
import '../widgets/state_widgets.dart';
import 'cart_screen.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final int productId;
  final Product? fallbackProduct;

  const ProductDetailScreen({
    super.key,
    required this.productId,
    this.fallbackProduct,
  });

  @override
  ConsumerState<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  int _selectedQuantity = 1;
  bool _isFavorite = false;
  int _selectedOptionIndex = 1; // Default to middle size / option (M)

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(
      productDetailProvider((id: widget.productId, fallback: widget.fallbackProduct)),
    );

    final cartNotifier = ref.read(cartProvider.notifier);
    final quantityInCart = cartNotifier.getProductQuantityInCart(widget.productId);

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
          leading: Padding(
            padding: const EdgeInsets.only(left: 12),
            child: LiquidGlassContainer(
              borderRadius: 20,
              padding: EdgeInsets.zero,
              onTap: () => Navigator.of(context).pop(),
              child: const Center(
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ),
          title: const Text(
            'Product Details',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: LiquidGlassContainer(
                borderRadius: 20,
                padding: const EdgeInsets.all(8),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const CartScreen()),
                  );
                },
                child: const Icon(
                  Icons.shopping_bag_outlined,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
          ],
        ),
        body: productAsync.when(
          data: (product) {
            final isClothing = product.category.toLowerCase().contains('clothing');
            final isJewelery = product.category.toLowerCase().contains('jewelery');

            return Stack(
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Hero Product Showcase Case
                      LiquidGlassContainer(
                        borderRadius: 32,
                        padding: const EdgeInsets.all(16),
                        child: AspectRatio(
                          aspectRatio: 4 / 5,
                          child: Stack(
                            children: [
                              Center(
                                child: Hero(
                                  tag: 'product_image_${product.id}',
                                  child: CachedNetworkImage(
                                    imageUrl: product.image,
                                    fit: BoxFit.contain,
                                    placeholder: (context, url) => const Center(
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Color(0xFFD4AF37),
                                      ),
                                    ),
                                    errorWidget: (context, url, error) => const Icon(
                                      Icons.broken_image_rounded,
                                      size: 60,
                                      color: Color(0xFF8C8C9A),
                                    ),
                                  ),
                                ),
                              ),
                              // Wishlist & Share Floating Buttons
                              Positioned(
                                top: 8,
                                right: 8,
                                child: Column(
                                  children: [
                                    LiquidGlassContainer(
                                      borderRadius: 20,
                                      padding: const EdgeInsets.all(8),
                                      onTap: () {
                                        setState(() {
                                          _isFavorite = !_isFavorite;
                                        });
                                      },
                                      child: Icon(
                                        _isFavorite
                                            ? Icons.favorite_rounded
                                            : Icons.favorite_border_rounded,
                                        color: _isFavorite
                                            ? const Color(0xFFD4AF37)
                                            : const Color(0xFF9E9EA8),
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    LiquidGlassContainer(
                                      borderRadius: 20,
                                      padding: const EdgeInsets.all(8),
                                      onTap: () {
                                        LiquidToast.show(
                                          context,
                                          title: 'LINK COPIED',
                                          message: product.title,
                                          icon: Icons.share_rounded,
                                        );
                                      },
                                      child: const Icon(
                                        Icons.share_outlined,
                                        color: Color(0xFF9E9EA8),
                                        size: 20,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Category Tag Badge
                              Positioned(
                                bottom: 8,
                                left: 8,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1E1E28),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                        color: const Color(0xFFD4AF37).withOpacity(0.4)),
                                  ),
                                  child: Text(
                                    product.category.toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFFD4AF37),
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Title & Price Section
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              product.title,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                height: 1.25,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '\$${product.price.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFFD4AF37),
                                ),
                              ),
                              const Text(
                                'In Stock',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF9E9EA8),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Ratings Row & Cart Indicator
                      Row(
                        children: [
                          Row(
                            children: List.generate(5, (index) {
                              final rate = product.rating.rate;
                              return Icon(
                                index < rate.floor()
                                    ? Icons.star_rounded
                                    : (index < rate
                                        ? Icons.star_half_rounded
                                        : Icons.star_outline_rounded),
                                size: 18,
                                color: const Color(0xFFD4AF37),
                              );
                            }),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${product.rating.rate}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '(${product.rating.count} Reviews)',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF9E9EA8),
                              decoration: TextDecoration.underline,
                            ),
                          ),
                          const Spacer(),
                          if (quantityInCart > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFD4AF37).withOpacity(0.18),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                    color: const Color(0xFFD4AF37).withOpacity(0.5)),
                              ),
                              child: Text(
                                '$quantityInCart in cart',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFD4AF37),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Product Description Section
                      const Text(
                        'DESCRIPTION',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        product.description,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF9E9EA8),
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Dynamic Options Selection (Size for Apparel, Finish for Jewelry/Tech)
                      Text(
                        isClothing ? 'SELECT SIZE' : (isJewelery ? 'FINISH' : 'COLOR / VARIANT'),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (isClothing)
                        Row(
                          children: [
                            _buildSizePill(0, 'S'),
                            const SizedBox(width: 10),
                            _buildSizePill(1, 'M'),
                            const SizedBox(width: 10),
                            _buildSizePill(2, 'L'),
                            const SizedBox(width: 10),
                            _buildSizePill(3, 'XL'),
                            const SizedBox(width: 10),
                            _buildSizePill(4, 'XXL'),
                          ],
                        )
                      else if (isJewelery)
                        Row(
                          children: [
                            _buildTextPill(0, 'Sterling Silver'),
                            const SizedBox(width: 10),
                            _buildTextPill(1, '18k Gold'),
                            const SizedBox(width: 10),
                            _buildTextPill(2, 'Rose Gold'),
                          ],
                        )
                      else
                        Row(
                          children: [
                            _buildColorOption(0, Colors.white, 'Pearl White'),
                            const SizedBox(width: 12),
                            _buildColorOption(1, const Color(0xFF1A1A24), 'Obsidian'),
                            const SizedBox(width: 12),
                            _buildColorOption(2, const Color(0xFFD4AF37), 'Subtle Gold'),
                          ],
                        ),
                      const SizedBox(height: 24),

                      // Dynamic Category Bento Grid
                      _buildDynamicBentoGrid(product.category),
                    ],
                  ),
                ),

                // Fixed Bottom Action Bar
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF0A0A0E).withOpacity(0.0),
                          const Color(0xFF0A0A0E).withOpacity(0.9),
                          const Color(0xFF0A0A0E),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: Row(
                      children: [
                        // Quantity Stepper
                        QuantitySelector(
                          quantity: _selectedQuantity,
                          onChanged: (val) {
                            setState(() {
                              _selectedQuantity = val;
                            });
                          },
                        ),
                        const SizedBox(width: 14),

                        // Gold Luxury Add to Cart Button
                        Expanded(
                          child: SizedBox(
                            height: 52,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                ref
                                    .read(cartProvider.notifier)
                                    .addProduct(product, quantity: _selectedQuantity);

                                 LiquidToast.show(
                                   context,
                                   title: 'ADDED TO CART',
                                   message: '$_selectedQuantity x ${product.title}',
                                   actionLabel: 'VIEW CART',
                                   onAction: () {
                                     Navigator.of(context).push(
                                       MaterialPageRoute(
                                           builder: (_) => const CartScreen()),
                                     );
                                   },
                                 );

                                setState(() {
                                  _selectedQuantity = 1;
                                });
                              },
                              icon: const Icon(Icons.shopping_bag_rounded, size: 20),
                              label: const Text(
                                'Add to Cart',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFD4AF37),
                                foregroundColor: const Color(0xFF0F0F14),
                                elevation: 8,
                                shadowColor: const Color(0xFFD4AF37).withOpacity(0.4),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
          loading: () => const LoadingView(message: 'Loading product details...'),
          error: (err, stack) => ErrorView(
            errorMessage: err.toString(),
            onRetry: () {
              ref.invalidate(productDetailProvider(
                  (id: widget.productId, fallback: widget.fallbackProduct)));
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSizePill(int index, String sizeLabel) {
    final isSelected = _selectedOptionIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedOptionIndex = index;
        });
      },
      child: LiquidGlassContainer(
        borderRadius: 16,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        color: isSelected
            ? const Color(0xFFD4AF37)
            : const Color(0xFF1E1E28).withOpacity(0.7),
        border: Border.all(
          color: isSelected ? const Color(0xFFD4AF37) : const Color(0xFFD4AF37).withOpacity(0.3),
        ),
        child: Text(
          sizeLabel,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: isSelected ? const Color(0xFF0F0F14) : Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildTextPill(int index, String label) {
    final isSelected = _selectedOptionIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedOptionIndex = index;
        });
      },
      child: LiquidGlassContainer(
        borderRadius: 16,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        color: isSelected
            ? const Color(0xFFD4AF37)
            : const Color(0xFF1E1E28).withOpacity(0.7),
        border: Border.all(
          color: isSelected ? const Color(0xFFD4AF37) : const Color(0xFFD4AF37).withOpacity(0.3),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isSelected ? const Color(0xFF0F0F14) : Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildColorOption(int index, Color color, String label) {
    final isSelected = _selectedOptionIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedOptionIndex = index;
        });
      },
      child: Container(
        width: 44,
        height: 44,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? const Color(0xFFD4AF37) : Colors.transparent,
            width: 2,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDynamicBentoGrid(String category) {
    final cat = category.toLowerCase();

    if (cat.contains('clothing')) {
      return const Row(
        children: [
          Expanded(
            child: LiquidGlassContainer(
              borderRadius: 16,
              padding: EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.checkroom_rounded,
                      color: Color(0xFFD4AF37), size: 22),
                  SizedBox(height: 8),
                  Text(
                    'Premium Fit',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Tailored for comfort.',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF9E9EA8),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: LiquidGlassContainer(
              borderRadius: 16,
              padding: EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.local_laundry_service_rounded,
                      color: Color(0xFFD4AF37), size: 22),
                  SizedBox(height: 8),
                  Text(
                    'Easy Care',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Machine washable fabric.',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF9E9EA8),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    } else if (cat.contains('jewelery')) {
      return const Row(
        children: [
          Expanded(
            child: LiquidGlassContainer(
              borderRadius: 16,
              padding: EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.diamond_rounded,
                      color: Color(0xFFD4AF37), size: 22),
                  SizedBox(height: 8),
                  Text(
                    'Certified Purity',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    '100% authentic craftsmanship.',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF9E9EA8),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: LiquidGlassContainer(
              borderRadius: 16,
              padding: EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.card_giftcard_rounded,
                      color: Color(0xFFD4AF37), size: 22),
                  SizedBox(height: 8),
                  Text(
                    'Gift Packaging',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Includes collector box.',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF9E9EA8),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    } else {
      return const Row(
        children: [
          Expanded(
            child: LiquidGlassContainer(
              borderRadius: 16,
              padding: EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.verified_rounded,
                      color: Color(0xFFD4AF37), size: 22),
                  SizedBox(height: 8),
                  Text(
                    'Official Warranty',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    '1-year manufacturer guarantee.',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF9E9EA8),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: LiquidGlassContainer(
              borderRadius: 16,
              padding: EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.bolt_rounded,
                      color: Color(0xFFD4AF37), size: 22),
                  SizedBox(height: 8),
                  Text(
                    'High Performance',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Maximum quality & durability.',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF9E9EA8),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }
  }
}
