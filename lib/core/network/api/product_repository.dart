import 'product_api.dart';
import '../../models/product/product_response.dart';
import '../../models/product/page_product_list_response.dart';

class ProductRepository {
  final ProductApi _api = ProductApi();

  Future<ProductResponse?> getProduct(int id) async {
    final res = await _api.getProduct(id);
    if (res.success && res.product != null) {
      return res.product;
    }
    return null;
  }

  Future<PageProductListResponse?> getProducts({
    int? type,
    int? page,
    int? limit,
  }) async {
    final res = await _api.getProducts(type: type, page: page, limit: limit);
    if (res.success && res.pageData != null) {
      return res.pageData;
    }
    return null;
  }

  Future<PageProductListResponse?> getUsedProducts({
    int? page,
    int? limit,
    String? sortBy,
    String? sortDir,
  }) async {
    final res = await _api.getUsedProducts(
      page: page,
      limit: limit,
      sortBy: sortBy,
      sortDir: sortDir,
    );
    if (res.success && res.pageData != null) {
      return res.pageData;
    }
    return null;
  }

  Future<ProductResponse?> createProduct(Map<String, dynamic> body) async {
    final res = await _api.createProduct(body);
    if (res.success && res.product != null) {
      return res.product;
    }
    return null;
  }

  Future<ProductResponse?> updateProduct(int id, Map<String, dynamic> body) async {
    final res = await _api.updateProduct(id, body);
    if (res.success && res.product != null) {
      return res.product;
    }
    return null;
  }

  Future<bool> deleteProduct(int id) async {
    return await _api.deleteProduct(id);
  }

  Future<bool> toggleFavorite(int productId) async {
    return await _api.toggleFavorite(productId);
  }

  Future<PageProductListResponse?> getSimilarProducts(
    int productId, {
    int? page,
    int? limit,
  }) async {
    final res = await _api.getSimilarProducts(
      productId,
      page: page,
      limit: limit,
    );
    if (res.success && res.pageData != null) {
      return res.pageData;
    }
    return null;
  }
}
