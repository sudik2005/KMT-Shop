import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/cart_item_model.dart';
import '../../data/models/product_model.dart';
import '../../data/services/storage_service.dart';
import 'core_providers.dart';

class CartNotifier extends StateNotifier<List<CartItem>> {
  final StorageService _storageService;

  CartNotifier(this._storageService) : super([]) {
    _loadCart();
  }

  void _loadCart() {
    state = _storageService.getCart();
  }

  void addProduct(Product product, {int quantity = 1}) {
    final index = state.indexWhere((item) => item.product.id == product.id);

    if (index >= 0) {
      final existingItem = state[index];
      final updatedList = List<CartItem>.from(state);
      updatedList[index] = existingItem.copyWith(
        quantity: existingItem.quantity + quantity,
      );
      state = updatedList;
    } else {
      state = [
        ...state,
        CartItem(product: product, quantity: quantity),
      ];
    }
    _persistCart();
  }

  void incrementQuantity(int productId) {
    final index = state.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      final updatedList = List<CartItem>.from(state);
      updatedList[index] = updatedList[index].copyWith(
        quantity: updatedList[index].quantity + 1,
      );
      state = updatedList;
      _persistCart();
    }
  }

  void decrementQuantity(int productId) {
    final index = state.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      final currentItem = state[index];
      if (currentItem.quantity > 1) {
        final updatedList = List<CartItem>.from(state);
        updatedList[index] = currentItem.copyWith(
          quantity: currentItem.quantity - 1,
        );
        state = updatedList;
      } else {
        removeProduct(productId);
        return;
      }
      _persistCart();
    }
  }

  void removeProduct(int productId) {
    state = state.where((item) => item.product.id != productId).toList();
    _persistCart();
  }

  void clearCart() {
    state = [];
    _storageService.clearCart();
  }

  void _persistCart() {
    _storageService.saveCart(state);
  }

  int getProductQuantityInCart(int productId) {
    final index = state.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      return state[index].quantity;
    }
    return 0;
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  final storageService = ref.watch(storageServiceProvider);
  return CartNotifier(storageService);
});

// Derived Providers
final cartTotalProvider = Provider<double>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold(0.0, (total, item) => total + item.totalPrice);
});

final cartItemCountProvider = Provider<int>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold(0, (count, item) => count + item.quantity);
});
