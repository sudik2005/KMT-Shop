import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/result.dart';
import '../../data/models/product_model.dart';
import '../../data/services/product_service.dart';
import 'core_providers.dart';

// --- Selected Category & Search Query State ---

final selectedCategoryProvider = StateProvider<String>((ref) => 'All');
final searchQueryProvider = StateProvider<String>((ref) => '');

// --- Categories Async Provider ---

final categoriesProvider = FutureProvider<List<String>>((ref) async {
  final productService = ref.watch(productServiceProvider);
  final result = await productService.getCategories();
  if (result is Success<List<String>>) {
    return ['All', ...result.data];
  }
  return ['All'];
});

// --- Product List Notifier & Provider ---

class ProductListNotifier extends StateNotifier<AsyncValue<List<Product>>> {
  final ProductService _productService;
  String _currentCategory = 'All';

  ProductListNotifier(this._productService) : super(const AsyncValue.loading()) {
    loadProducts('All');
  }

  Future<void> loadProducts(String category) async {
    _currentCategory = category;
    state = const AsyncValue.loading();

    final Result<List<Product>> result;
    if (category == 'All') {
      result = await _productService.getAllProducts();
    } else {
      result = await _productService.getProductsByCategory(category);
    }

    if (result is Success<List<Product>>) {
      state = AsyncValue.data(result.data);
    } else if (result is Failure<List<Product>>) {
      state = AsyncValue.error(result.exception, StackTrace.current);
    }
  }

  Future<void> refresh() async {
    await loadProducts(_currentCategory);
  }
}

final productListProvider =
    StateNotifierProvider<ProductListNotifier, AsyncValue<List<Product>>>((ref) {
  final productService = ref.watch(productServiceProvider);
  return ProductListNotifier(productService);
});

// --- Derived Visible Products Provider (Category + Search Query Filter) ---

final visibleProductsProvider = Provider<AsyncValue<List<Product>>>((ref) {
  final productsAsync = ref.watch(productListProvider);
  final searchQuery = ref.watch(searchQueryProvider).trim().toLowerCase();

  return productsAsync.whenData((products) {
    if (searchQuery.isEmpty) {
      return products;
    }
    return products.where((product) {
      return product.title.toLowerCase().contains(searchQuery);
    }).toList();
  });
});

// --- Product Detail Family Provider ---

final productDetailProvider =
    FutureProvider.family<Product, ({int id, Product? fallback})>((ref, arg) async {
  final productService = ref.watch(productServiceProvider);
  final result = await productService.getProductById(arg.id);

  if (result is Success<Product>) {
    return result.data;
  } else if (arg.fallback != null) {
    return arg.fallback!;
  } else {
    throw (result as Failure).exception;
  }
});
