import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'auth_interceptor.dart';
import 'token_storage.dart';
import '../../models/product/product_list_response.dart';
import '../../models/garagesale/garage_sale_list_response.dart'
    show GarageSaleListResponse;
import '../../data/dummy_data.dart';

class RecommendationApi {
  static String get _baseUrl => dotenv.env['BASE_URL'] ?? '';
  static bool get _isDummyMode =>
      dotenv.env['DUMMY_MODE']?.toLowerCase() == 'true';
  final AuthClient _client = AuthClient(http.Client());

  Future<List<String>> getPopularProductTags({int? limit}) async {
    if (_isDummyMode) {
      await Future.delayed(Duration(milliseconds: 300));

      final productTags = {
        1: ['#Fashion', '#Streetwear', '#Clothing'],
        2: ['#Sale', '#Electronics', '#Tech'],
        3: ['#Electronics', '#Audio', '#Tech'],
        4: ['#Vintage', '#Camera', '#Photography'],
        5: ['#Vintage', '#Interior', '#Furniture'],
        6: ['#Tech', '#Keyboard', '#Gaming'],
        7: ['#Gaming', '#Tech', '#Electronics'],
        8: ['#Furniture', '#Tech', '#Office'],
        9: ['#Tech', '#Electronics', '#Accessories'],
        10: ['#Office', '#Accessories', '#Furniture'],
      };

      final trendingProductTags = {
        1: ['#Tech', '#Phone', '#Apple'],
        2: ['#Tech', '#Laptop', '#Apple'],
        3: ['#Tech', '#Audio', '#Apple'],
        4: ['#Fashion', '#Sneakers', '#Nike'],
        5: ['#Tech', '#Audio', '#Sony'],
        6: ['#Tech', '#Tablet', '#Apple'],
        7: ['#Tech', '#Camera', '#Canon'],
        8: ['#Home', '#Appliances', '#Dyson'],
        9: ['#Auto', '#Electric', '#Tesla'],
        10: ['#Fashion', '#Watch', '#Luxury'],
      };

      final Map<String, int> tagCounts = {};
      for (var tags in productTags.values) {
        for (var tag in tags) {
          final cleanTag = tag.replaceFirst('#', '');
          tagCounts[cleanTag] = (tagCounts[cleanTag] ?? 0) + 1;
        }
      }
      for (var tags in trendingProductTags.values) {
        for (var tag in tags) {
          final cleanTag = tag.replaceFirst('#', '');
          tagCounts[cleanTag] = (tagCounts[cleanTag] ?? 0) + 1;
        }
      }

      final sortedTags = tagCounts.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      final result = sortedTags.map((e) => e.key).toList();
      return limit != null && limit < result.length
          ? result.sublist(0, limit)
          : result;
    }

    final queryParams = <String, String>{};
    if (limit != null) queryParams['limit'] = limit.toString();
    final uri = Uri.parse(
      '$_baseUrl/api/v1/recommendations/products/tags',
    ).replace(queryParameters: queryParams);
    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => e.toString()).toList();
    }
    return [];
  }

  Future<List<String>> getPopularGarageSaleTags({int? limit}) async {
    if (_isDummyMode) {
      await Future.delayed(Duration(milliseconds: 300));

      final garageSaleTags = {
        1: ['#Furniture', '#Clothes', '#Good Condition'],
        2: ['#Electronics', '#Home Decor', '#Appliances'],
        3: ['#Office', '#Storage', '#Furniture'],
      };

      final Map<String, int> tagCounts = {};
      for (var tags in garageSaleTags.values) {
        for (var tag in tags) {
          final cleanTag = tag.replaceFirst('#', '');
          tagCounts[cleanTag] = (tagCounts[cleanTag] ?? 0) + 1;
        }
      }

      final sortedTags = tagCounts.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      final result = sortedTags.map((e) => e.key).toList();
      return limit != null && limit < result.length
          ? result.sublist(0, limit)
          : result;
    }

    final queryParams = <String, String>{};
    if (limit != null) queryParams['limit'] = limit.toString();
    final uri = Uri.parse(
      '$_baseUrl/api/v1/recommendations/garage-sales/tags',
    ).replace(queryParameters: queryParams);
    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => e.toString()).toList();
    }
    return [];
  }

  Future<List<ProductListResponse>> getRecommendedProducts({
    double? latitude,
    double? longitude,
    int? page,
    int? limit,
  }) async {
    if (_isDummyMode) {
      await Future.delayed(Duration(milliseconds: 500));
      return DummyData.getDummyProductList();
    }

    final token = TokenStorage.accessToken;
    if (token == null) {
      return [];
    }

    final queryParams = <String, String>{};
    if (latitude != null) queryParams['latitude'] = latitude.toString();
    if (longitude != null) queryParams['longitude'] = longitude.toString();
    if (page != null) queryParams['page'] = page.toString();
    if (limit != null) queryParams['limit'] = limit.toString();

    final uri = Uri.parse(
      '$_baseUrl/api/v1/recommendations/products',
    ).replace(queryParameters: queryParams);
    final response = await _client.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => ProductListResponse.fromJson(e)).toList();
    }
    return [];
  }

  Future<List<ProductListResponse>> getTrendingProducts({
    int? page,
    int? limit,
  }) async {
    if (_isDummyMode) {
      await Future.delayed(Duration(milliseconds: 500));
      return DummyData.getDummyProductList();
    }

    final queryParams = <String, String>{};
    if (page != null) queryParams['page'] = page.toString();
    if (limit != null) queryParams['limit'] = limit.toString();

    final uri = Uri.parse(
      '$_baseUrl/api/v1/recommendations/products/trending',
    ).replace(queryParameters: queryParams);
    final response = await _client.get(
      uri,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => ProductListResponse.fromJson(e)).toList();
    }
    return [];
  }

  Future<List<GarageSaleListResponse>> getRecommendedGarageSales({
    double? latitude,
    double? longitude,
    int? page,
    int? limit,
  }) async {
    final token = TokenStorage.accessToken;
    if (token == null) {
      return [];
    }

    if (_isDummyMode) {
      await Future.delayed(Duration(milliseconds: 500));
      final dummyData = DummyData.getDummyGarageSaleList();
      return dummyData;
    }

    final queryParams = <String, String>{};
    if (latitude != null) queryParams['latitude'] = latitude.toString();
    if (longitude != null) queryParams['longitude'] = longitude.toString();
    if (page != null) queryParams['page'] = page.toString();
    if (limit != null) queryParams['limit'] = limit.toString();

    final uri = Uri.parse(
      '$_baseUrl/api/v1/recommendations/garage-sales',
    ).replace(queryParameters: queryParams);
    final response = await _client.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => GarageSaleListResponse.fromJson(e)).toList();
    }
    return [];
  }
}
