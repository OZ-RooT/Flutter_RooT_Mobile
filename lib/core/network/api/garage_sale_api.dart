import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'auth_interceptor.dart';
import 'token_storage.dart';
import '../../models/garagesale/api_response_garage_sale_detail.dart';
import '../../models/garagesale/api_response_garage_sale_list.dart';
import '../../models/garagesale/api_response_garage_sale_response.dart';
import '../../data/dummy_data.dart';

class GarageSaleApi {
  static String get _baseUrl => dotenv.env['BASE_URL'] ?? '';
  static bool get _isDummyMode => dotenv.env['DUMMY_MODE']?.toLowerCase() == 'true';
  final AuthClient _client = AuthClient(http.Client());

  Future<ApiResponseGarageSaleDetailResponse> getGarageSaleDetail(
    int id, {
    int? productPage,
    int? productLimit,
  }) async {
    if (_isDummyMode) {
      await Future.delayed(Duration(milliseconds: 500));
      return ApiResponseGarageSaleDetailResponse(
        success: true,
        detail: DummyData.getDummyGarageSaleDetail(id),
      );
    }
    
    final token = TokenStorage.accessToken;
    final queryParams = <String, String>{};
    if (productPage != null) queryParams['productPage'] = productPage.toString();
    if (productLimit != null) queryParams['productLimit'] = productLimit.toString();
    final uri = Uri.parse('$_baseUrl/api/v1/garage-sales/$id/detail').replace(queryParameters: queryParams);
    final response = await _client.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    return ApiResponseGarageSaleDetailResponse.fromJson(jsonDecode(response.body));
  }

  Future<ApiResponseGarageSaleListResponse> getGarageSales({
    double? lat,
    double? lng,
    double? radius,
  }) async {
    if (_isDummyMode) {
      await Future.delayed(Duration(milliseconds: 500));
      return ApiResponseGarageSaleListResponse(
        success: true,
        garageSales: DummyData.getDummyGarageSaleList(),
      );
    }
    
    final token = TokenStorage.accessToken;
    final queryParams = <String, String>{};
    if (lat != null) queryParams['lat'] = lat.toString();
    if (lng != null) queryParams['lng'] = lng.toString();
    if (radius != null) queryParams['radius'] = radius.toString();
    final uri = Uri.parse('$_baseUrl/api/v1/garage-sales').replace(queryParameters: queryParams);
    final response = await _client.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    return ApiResponseGarageSaleListResponse.fromJson(jsonDecode(response.body));
  }

  Future<ApiResponseGarageSaleResponse> createGarageSale(Map<String, dynamic> body) async {
    final token = TokenStorage.accessToken;
    if (token == null) {
      throw Exception('인증이 필요합니다');
    }
    final response = await _client.post(
      Uri.parse('$_baseUrl/api/v1/garage-sales'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );
    return ApiResponseGarageSaleResponse.fromJson(jsonDecode(response.body));
  }

  Future<ApiResponseGarageSaleResponse> updateGarageSale(int id, Map<String, dynamic> body) async {
    final token = TokenStorage.accessToken;
    if (token == null) {
      throw Exception('인증이 필요합니다');
    }
    final response = await _client.put(
      Uri.parse('$_baseUrl/api/v1/garage-sales/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );
    return ApiResponseGarageSaleResponse.fromJson(jsonDecode(response.body));
  }

  Future<bool> deleteGarageSale(int id) async {
    final token = TokenStorage.accessToken;
    if (token == null) {
      throw Exception('인증이 필요합니다');
    }
    final response = await _client.delete(
      Uri.parse('$_baseUrl/api/v1/garage-sales/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    return response.statusCode >= 200 && response.statusCode < 300;
  }

  Future<bool> toggleFavorite(int garageSaleId) async {
    if (_isDummyMode) {
      await Future.delayed(Duration(milliseconds: 300));
      return true;
    }
    
    final token = TokenStorage.accessToken;
    if (token == null) {
      throw Exception('인증이 필요합니다');
    }
    final response = await _client.post(
      Uri.parse('$_baseUrl/api/v1/garage-sales/$garageSaleId/favorite'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    return response.statusCode >= 200 && response.statusCode < 300;
  }

}
