import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'auth_interceptor.dart';
import 'token_storage.dart';
import '../../models/product/api_response_product.dart';
import '../../models/product/api_response_page_product_list.dart';
import '../../models/product/product_list_response.dart';
import '../../models/product/page_product_list_response.dart';
import '../../data/dummy_data.dart';

class ProductApi {
  static String get _baseUrl => dotenv.env['BASE_URL'] ?? '';
  static bool get _isDummyMode =>
      dotenv.env['DUMMY_MODE']?.toLowerCase() == 'true';
  final AuthClient _client = AuthClient(http.Client());

  Future<ApiResponseProductResponse> getProduct(int id) async {
    if (_isDummyMode) {
      await Future.delayed(Duration(milliseconds: 500));
      return ApiResponseProductResponse(
        success: true,
        product: DummyData.getDummyProductResponse(id),
      );
    }

    final token = TokenStorage.accessToken;
    final response = await _client.get(
      Uri.parse('$_baseUrl/api/v1/products/$id'),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    return ApiResponseProductResponse.fromJson(jsonDecode(response.body));
  }

  Future<ApiResponsePageProductListResponse> getProducts({
    int? type,
    int? page,
    int? limit,
  }) async {
    if (_isDummyMode) {
      await Future.delayed(Duration(milliseconds: 500));
      return ApiResponsePageProductListResponse(
        success: true,
        pageData: _getDummyPageProductListFromDummyData(),
      );
    }

    final token = TokenStorage.accessToken;
    final queryParams = <String, String>{};
    if (type != null) queryParams['type'] = type.toString();
    if (page != null) queryParams['page'] = page.toString();
    if (limit != null) queryParams['limit'] = limit.toString();
    final uri = Uri.parse(
      '$_baseUrl/api/v1/products',
    ).replace(queryParameters: queryParams);
    final response = await _client.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    return ApiResponsePageProductListResponse.fromJson(
      jsonDecode(response.body),
    );
  }

  Future<ApiResponsePageProductListResponse> getUsedProducts({
    int? page,
    int? limit,
    String? sortBy,
    String? sortDir,
  }) async {
    if (_isDummyMode) {
      await Future.delayed(Duration(milliseconds: 500));
      return ApiResponsePageProductListResponse(
        success: true,
        pageData: _getDummyPageProductListFromDummyData(),
      );
    }

    final token = TokenStorage.accessToken;
    final queryParams = <String, String>{};
    if (page != null) queryParams['page'] = page.toString();
    if (limit != null) queryParams['limit'] = limit.toString();
    if (sortBy != null) queryParams['sortBy'] = sortBy;
    if (sortDir != null) queryParams['sortDir'] = sortDir;
    final uri = Uri.parse(
      '$_baseUrl/api/v1/products/used',
    ).replace(queryParameters: queryParams);
    final response = await _client.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    print(response.body.toString());
    return ApiResponsePageProductListResponse.fromJson(
      jsonDecode(response.body),
    );
  }

  Future<ApiResponseProductResponse> createProduct(
    Map<String, dynamic> body,
  ) async {
    final token = TokenStorage.accessToken;
    if (token == null) {
      throw Exception('인증이 필요합니다');
    }
    final response = await _client.post(
      Uri.parse('$_baseUrl/api/v1/products'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );
    return ApiResponseProductResponse.fromJson(jsonDecode(response.body));
  }

  Future<ApiResponseProductResponse> updateProduct(
    int id,
    Map<String, dynamic> body,
  ) async {
    final token = TokenStorage.accessToken;
    if (token == null) {
      throw Exception('인증이 필요합니다');
    }
    final response = await _client.put(
      Uri.parse('$_baseUrl/api/v1/products/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );
    return ApiResponseProductResponse.fromJson(jsonDecode(response.body));
  }

  Future<bool> deleteProduct(int id) async {
    final token = TokenStorage.accessToken;
    if (token == null) {
      throw Exception('인증이 필요합니다');
    }
    final response = await _client.delete(
      Uri.parse('$_baseUrl/api/v1/products/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    return response.statusCode >= 200 && response.statusCode < 300;
  }

  Future<bool> toggleFavorite(int productId) async {
    if (_isDummyMode) {
      await Future.delayed(Duration(milliseconds: 300));
      return true;
    }

    final token = TokenStorage.accessToken;
    if (token == null) {
      throw Exception('인증이 필요합니다');
    }
    final response = await _client.post(
      Uri.parse('$_baseUrl/api/v1/products/$productId/favorite'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    return response.statusCode >= 200 && response.statusCode < 300;
  }

  Future<ApiResponsePageProductListResponse> getSimilarProducts(
    int productId, {
    int? page,
    int? limit,
  }) async {
    if (_isDummyMode) {
      await Future.delayed(Duration(milliseconds: 500));
      return ApiResponsePageProductListResponse(
        success: true,
        pageData: _getDummySimilarProductsFromDummyData(productId, limit: limit ?? 5),
      );
    }

    final queryParams = <String, String>{};
    if (page != null) queryParams['page'] = page.toString();
    if (limit != null) queryParams['limit'] = limit.toString();

    final uri = Uri.parse(
      '$_baseUrl/api/v1/products/$productId/similar',
    ).replace(queryParameters: queryParams);
    final response = await _client.get(
      uri,
      headers: {'Content-Type': 'application/json'},
    );

    return ApiResponsePageProductListResponse.fromJson(
      jsonDecode(response.body),
    );
  }

  PageProductListResponse _getDummySimilarProductsFromDummyData(
    int productId, {
    int? limit,
  }) {
    final validLimit = limit ?? 5;
    final allProducts = DummyData.getDummyProductList(limit: 10)
        .map((p) => ProductListResponse.fromProductResponse(DummyData.getDummyProductResponse(p.id)))
        .toList();

    final similarProducts = allProducts
        .where((p) => p.id != productId)
        .take(validLimit)
        .toList();

    return PageProductListResponse(
      totalPages: 1,
      totalElements: similarProducts.length,
      size: validLimit,
      content: similarProducts,
      number: 0,
      first: true,
      numberOfElements: similarProducts.length,
      last: true,
      empty: similarProducts.isEmpty,
    );
  }

  PageProductListResponse _getDummyPageProductListFromDummyData() {
    final products = DummyData.getDummyProductList(limit: 10);
    return PageProductListResponse(
      totalPages: 1,
      totalElements: 10,
      size: 20,
      content: products,
      number: 0,
      first: true,
      numberOfElements: 10,
      last: true,
      empty: false,
    );
  }
}
