import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/cart_provider.dart';
import '../providers/core_providers.dart';
import '../widgets/liquid_glass_container.dart';
import '../widgets/liquid_toast.dart';
import '../widgets/quantity_selector.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  void _showClearCartDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: const Color(0xFFFFF8F6),
        title: const Text(
          'Clear Shopping Cart?',
          style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2B2430)),
        ),
        content: const Text(
          'Are you sure you want to remove all items from your cart? This action cannot be undone.',
          style: TextStyle(color: Color(0xFF6B6570), height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF6B6570))),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(cartProvider.notifier).clearCart();
              Navigator.of(ctx).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFBA1A1A),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }

  void _showSimulatedCheckoutDialog(BuildContext context, WidgetRef ref, double total) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: const Color(0xFFFFF8F6),
        title: Row(
          children: const [
            Icon(Icons.check_circle_outline_rounded, color: Color(0xFF7DAC81), size: 28),
            SizedBox(width: 10),
            Text(
              'Confirm Order',
              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2B2430)),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Thank you for shopping with KMT Shop!',
              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2B2430)),
            ),
            const SizedBox(height: 8),
            Text(
              'Total Amount: \$${total.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: Color(0xFFFF7A3C),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'This is a simulated checkout process. Clicking confirm will place your order and reset your cart.',
              style: TextStyle(fontSize: 13, color: Color(0xFF6B6570), height: 1.4),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF6B6570))),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(cartProvider.notifier).clearCart();
              Navigator.of(ctx).pop();

              LiquidToast.show(
                context,
                title: 'ORDER CONFIRMED',
                message: 'Order placed successfully! Thank you.',
                icon: Icons.check_circle_rounded,
                iconColor: const Color(0xFF7DAC81),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF7A3C),
              foregroundColor: Colors.white,
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            child: const Text('Confirm & Place Order'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final total = ref.watch(cartTotalProvider);

    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(-1.0, -1.0),
          radius: 1.6,
          colors: [
            Color(0xFFFDEBD8),
            Color(0xFFFFF8F6),
            Color(0xFFE3EFFB),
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
              onTap: () {
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                } else {
                  ref.read(bottomNavIndexProvider.notifier).state = 0;
                }
              },
              child: const Center(
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Color(0xFF2B2430),
                  size: 18,
                ),
              ),
            ),
          ),
          title: const Text(
            'Shopping Cart',
            style: TextStyle(
              color: Color(0xFF2B2430),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            if (cart.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: TextButton.icon(
                  onPressed: () => _showClearCartDialog(context, ref),
                  icon: const Icon(Icons.delete_outline_rounded,
                      size: 18, color: Color(0xFFBA1A1A)),
                  label: const Text(
                    'Clear All',
                    style: TextStyle(
                      color: Color(0xFFBA1A1A),
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
        body: cart.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      LiquidGlassContainer(
                        borderRadius: 60,
                        padding: const EdgeInsets.all(24),
                        child: const Icon(
                          Icons.shopping_bag_outlined,
                          size: 64,
                          color: Color(0xFFFF7A3C),
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Your bag is empty',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2B2430),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Looks like you haven\'t added anything to your cart yet.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF6B6570),
                          height: 1.4,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () {
                          if (Navigator.of(context).canPop()) {
                            Navigator.of(context).pop();
                          } else {
                            ref.read(bottomNavIndexProvider.notifier).state = 0;
                          }
                        },
                        icon: const Icon(Icons.explore_outlined, size: 18),
                        label: const Text('Browse Products'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF7A3C),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 4,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : Column(
                children: [
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      itemCount: cart.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final item = cart[index];
                        final product = item.product;

                        return LiquidGlassContainer(
                          borderRadius: 20,
                          padding: const EdgeInsets.all(12),
                          child: Stack(
                            children: [
                              Row(
                                children: [
                                  // Thumbnail
                                  Container(
                                    width: 80,
                                    height: 80,
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFE9E2).withOpacity(0.5),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                          color: Colors.white.withOpacity(0.5)),
                                    ),
                                    child: CachedNetworkImage(
                                      imageUrl: product.image,
                                      fit: BoxFit.contain,
                                      errorWidget: (_, __, ___) => const Icon(
                                        Icons.broken_image_rounded,
                                        color: Color(0xFF8C7167),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),

                                  // Item Information
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.only(right: 28),
                                          child: Text(
                                            product.title,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF2B2430),
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          product.category.toUpperCase(),
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFFFF7A3C),
                                            letterSpacing: 0.8,
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              '\$${(product.price * item.quantity).toStringAsFixed(2)}',
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w800,
                                                color: Color(0xFF2B2430),
                                              ),
                                            ),
                                            // Stepper Controls
                                            QuantitySelector(
                                              quantity: item.quantity,
                                              onChanged: (val) {
                                                if (val > item.quantity) {
                                                  ref
                                                      .read(cartProvider.notifier)
                                                      .incrementQuantity(
                                                          product.id);
                                                } else {
                                                  ref
                                                      .read(cartProvider.notifier)
                                                      .decrementQuantity(
                                                          product.id);
                                                }
                                              },
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              // Absolute Remove Item Button
                              Positioned(
                                top: 0,
                                right: 0,
                                child: GestureDetector(
                                  onTap: () {
                                    ref
                                        .read(cartProvider.notifier)
                                        .removeProduct(product.id);
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    child: const Icon(
                                      Icons.close_rounded,
                                      color: Color(0xFF8C7167),
                                      size: 18,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  // Order Summary Card & Checkout Action Sheet
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 110),
                    child: LiquidGlassContainer(
                      borderRadius: 24,
                      padding: const EdgeInsets.all(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFA43D00).withOpacity(0.1),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Subtotal',
                                style: TextStyle(
                                  color: Color(0xFF6B6570),
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                '\$${total.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2B2430),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: const [
                              Text(
                                'Shipping',
                                style: TextStyle(
                                  color: Color(0xFF6B6570),
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                'FREE',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF7DAC81),
                                ),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Divider(
                              height: 1,
                              color: const Color(0xFFDFC0B4).withOpacity(0.5),
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Total',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2B2430),
                                ),
                              ),
                              Text(
                                '\$${total.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFFFF7A3C),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Proceed to Checkout Button
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              onPressed: () => _showSimulatedCheckoutDialog(
                                  context, ref, total),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFF7A3C),
                                foregroundColor: Colors.white,
                                elevation: 8,
                                shadowColor:
                                    const Color(0xFFFF7A3C).withOpacity(0.4),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Text(
                                    'Proceed to Checkout',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Icon(Icons.arrow_forward_rounded, size: 20),
                                ],
                              ),
                            ),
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
