import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../../core/constants/app_constants.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';
import '../models/user_model.dart';

class StorageService {
  final Box _sessionBox;
  final Box _cartBox;
  final Box _productsBox;

  StorageService._(this._sessionBox, this._cartBox, this._productsBox);

  /// Initialize Hive and open session, cart, and products boxes.
  static Future<StorageService> init() async {
    await Hive.initFlutter();
    final sessionBox = await Hive.openBox(AppConstants.sessionBoxName);
    final cartBox = await Hive.openBox(AppConstants.cartBoxName);
    final productsBox = await Hive.openBox(AppConstants.productsBoxName);
    return StorageService._(sessionBox, cartBox, productsBox);
  }

  // --- Session Management ---

  Future<void> saveSession({required String token, required AppUser user}) async {
    await _sessionBox.put(AppConstants.tokenKey, token);
    await _sessionBox.put(AppConstants.userKey, jsonEncode(user.toJson()));
  }

  String? getToken() {
    return _sessionBox.get(AppConstants.tokenKey) as String?;
  }

  AppUser? getUser() {
    final rawUser = _sessionBox.get(AppConstants.userKey) as String?;
    if (rawUser != null && rawUser.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawUser) as Map<String, dynamic>;
        return AppUser.fromJson(decoded);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  bool isLoggedIn() {
    final token = getToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> clearSession() async {
    await _sessionBox.delete(AppConstants.tokenKey);
    await _sessionBox.delete(AppConstants.userKey);
  }

  // --- Cart Management ---

  List<CartItem> getCart() {
    final rawCart = _cartBox.get(AppConstants.cartItemsKey);
    if (rawCart is List) {
      try {
        return rawCart.map((item) {
          if (item is Map) {
            return CartItem.fromJson(Map<String, dynamic>.from(item));
          } else if (item is String) {
            return CartItem.fromJson(jsonDecode(item) as Map<String, dynamic>);
          }
          throw Exception('Invalid cart item format');
        }).toList();
      } catch (_) {
        return [];
      }
    }
    return [];
  }

  Future<void> saveCart(List<CartItem> cartItems) async {
    final serialized = cartItems.map((item) => item.toJson()).toList();
    await _cartBox.put(AppConstants.cartItemsKey, serialized);
  }

  Future<void> clearCart() async {
    await _cartBox.delete(AppConstants.cartItemsKey);
  }

  // --- Product Catalog Offline Caching ---

  List<Product> getCachedProducts() {
    final rawProducts = _productsBox.get(AppConstants.productsKey);
    if (rawProducts is List) {
      try {
        return rawProducts.map((item) {
          if (item is Map) {
            return Product.fromJson(Map<String, dynamic>.from(item));
          } else if (item is String) {
            return Product.fromJson(jsonDecode(item) as Map<String, dynamic>);
          }
          throw Exception('Invalid product cache format');
        }).toList();
      } catch (_) {
        return [];
      }
    }
    return [];
  }

  Future<void> saveCachedProducts(List<Product> products) async {
    final serialized = products.map((p) => p.toJson()).toList();
    await _productsBox.put(AppConstants.productsKey, serialized);
  }

  List<String> getCachedCategories() {
    final rawCategories = _productsBox.get(AppConstants.categoriesKey);
    if (rawCategories is List) {
      return rawCategories.map((c) => c.toString()).toList();
    }
    return [];
  }

  Future<void> saveCachedCategories(List<String> categories) async {
    await _productsBox.put(AppConstants.categoriesKey, categories);
  }
}
