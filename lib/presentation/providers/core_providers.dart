import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_client.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/product_service.dart';
import '../../data/services/storage_service.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient();
});

final productServiceProvider = Provider<ProductService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final storageService = ref.watch(storageServiceProvider);
  return ProductService(apiClient, storageService);
});

final authServiceProvider = Provider<AuthService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return AuthService(apiClient);
});

final storageServiceProvider = Provider<StorageService>((ref) {
  throw UnimplementedError('storageServiceProvider must be overridden in main() with initialized instance');
});

final bottomNavIndexProvider = StateProvider<int>((ref) => 0);
