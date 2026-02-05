import 'garage_sale_api.dart';
import '../../models/garagesale/garage_sale_detail_response.dart';
import '../../models/garagesale/garage_sale_list_response.dart';
import '../../models/garagesale/garage_sale_response.dart';

class GarageSaleRepository {
  final GarageSaleApi _api = GarageSaleApi();

  Future<GarageSaleDetailResponse?> getGarageSaleDetail(
    int id, {
    int? productPage,
    int? productLimit,
  }) async {
    final res = await _api.getGarageSaleDetail(
      id,
      productPage: productPage,
      productLimit: productLimit,
    );
    if (res.success && res.detail != null) {
      return res.detail;
    }
    return null;
  }

  Future<List<GarageSaleListResponse>> getGarageSales({
    double? lat,
    double? lng,
    double? radius,
  }) async {
    final res = await _api.getGarageSales(
      lat: lat,
      lng: lng,
      radius: radius,
    );
    if (res.success && res.garageSales != null) {
      return res.garageSales!;
    }
    return [];
  }

  Future<GarageSaleResponse?> createGarageSale(Map<String, dynamic> body) async {
    final res = await _api.createGarageSale(body);
    if (res.success && res.garageSale != null) {
      return res.garageSale;
    }
    return null;
  }

  Future<GarageSaleResponse?> updateGarageSale(int id, Map<String, dynamic> body) async {
    final res = await _api.updateGarageSale(id, body);
    if (res.success && res.garageSale != null) {
      return res.garageSale;
    }
    return null;
  }

  Future<bool> deleteGarageSale(int id) async {
    return await _api.deleteGarageSale(id);
  }

  Future<bool> toggleFavorite(int garageSaleId) async {
    return await _api.toggleFavorite(garageSaleId);
  }
}
