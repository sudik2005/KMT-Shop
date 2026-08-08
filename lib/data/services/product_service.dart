import '../../core/constants/app_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/result.dart';
import '../models/product_model.dart';
import 'storage_service.dart';

class ProductService {
  final ApiClient _apiClient;
  final StorageService? _storageService;

  ProductService(this._apiClient, [this._storageService]);

  Future<Result<List<Product>>> getAllProducts() async {
    final result = await _apiClient.get<List<Product>>(
      endpoint: AppConstants.productsEndpoint,
      parser: (json) {
        if (json is List) {
          return json
              .map((item) => Product.fromJson(item as Map<String, dynamic>))
              .toList();
        }
        return [];
      },
    );

    if (result is Success<List<Product>>) {
      if (result.data.isNotEmpty) {
        _storageService?.saveCachedProducts(result.data);
      }
      return result;
    }

    // Offline Fallback: Return disk cached products
    final cached = _storageService?.getCachedProducts() ?? [];
    if (cached.isNotEmpty) {
      return Success(cached);
    }

    return result;
  }

  Future<Result<Product>> getProductById(int id) async {
    final result = await _apiClient.get<Product>(
      endpoint: AppConstants.productByIdEndpoint(id),
      parser: (json) => Product.fromJson(json as Map<String, dynamic>),
    );

    if (result is Success<Product>) {
      return result;
    }

    // Offline Fallback: Find product from cached catalog
    final cached = _storageService?.getCachedProducts() ?? [];
    final matched = cached.firstWhere(
      (p) => p.id == id,
      orElse: () => const Product(
        id: 0,
        title: '',
        price: 0,
        description: '',
        category: '',
        image: '',
        rating: Rating(rate: 0, count: 0),
      ),
    );
    if (matched.id != 0) {
      return Success(matched);
    }

    return result;
  }

  Future<Result<List<Product>>> getProductsByCategory(String category) async {
    final result = await _apiClient.get<List<Product>>(
      endpoint: AppConstants.productsByCategoryEndpoint(category),
      parser: (json) {
        if (json is List) {
          return json
              .map((item) => Product.fromJson(item as Map<String, dynamic>))
              .toList();
        }
        return [];
      },
    );

    if (result is Success<List<Product>>) {
      return result;
    }

    // Offline Fallback: Filter cached products by category
    final cached = _storageService?.getCachedProducts() ?? [];
    final filtered = cached
        .where((p) => p.category.toLowerCase() == category.toLowerCase())
        .toList();
    if (filtered.isNotEmpty) {
      return Success(filtered);
    }

    return result;
  }

  Future<Result<List<String>>> getCategories() async {
    final result = await _apiClient.get<List<String>>(
      endpoint: AppConstants.categoriesEndpoint,
      parser: (json) {
        if (json is List) {
          return json.map((item) => item.toString()).toList();
        }
        return [];
      },
    );

    if (result is Success<List<String>>) {
      if (result.data.isNotEmpty) {
        _storageService?.saveCachedCategories(result.data);
      }
      return result;
    }

    // Offline Fallback: Return cached categories
    final cachedCategories = _storageService?.getCachedCategories() ?? [];
    if (cachedCategories.isNotEmpty) {
      return Success(cachedCategories);
    }

    return result;
  }
}
