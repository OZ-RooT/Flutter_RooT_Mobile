import 'package:get/get.dart';
import '../../../core/network/api/garage_sale_repository.dart';
import '../../../core/models/garagesale/garage_sale_detail_response.dart';
import '../../../core/models/garagesale/garage_sale_list_response.dart';
import '../../../core/data/dummy_data.dart';
import '../../../core/network/api/token_storage.dart';

class GarageSaleController extends GetxController {
  final GarageSaleRepository _repo = GarageSaleRepository();

  var isLoading = false.obs;
  var error = ''.obs;
  var garageSaleDetail = Rxn<GarageSaleDetailResponse>();
  var garageSales = <GarageSaleListResponse>[].obs;
  var isFavorite = false.obs;
  var selectedGarageSaleIdForMap = Rxn<int>();
  int? _loadingGarageSaleId;

  Future<void> loadGarageSaleDetail(
    int id, {
    int? productPage,
    int? productLimit,
  }) async {
    if (_loadingGarageSaleId == id && isLoading.value) {
      return;
    }
    
    _loadingGarageSaleId = id;
    
    Future.microtask(() {
      garageSaleDetail.value = null;
      isLoading.value = true;
      error.value = '';
    });
    
    try {
      final result = await _repo.getGarageSaleDetail(
        id,
        productPage: productPage,
        productLimit: productLimit,
      );
      if (result != null) {
        garageSaleDetail.value = result;
      } else {
        garageSaleDetail.value = DummyData.getDummyGarageSaleDetail(id);
      }
    } catch (e) {
      garageSaleDetail.value = DummyData.getDummyGarageSaleDetail(id);
    } finally {
      isLoading.value = false;
      _loadingGarageSaleId = null;
    }
  }


  Future<void> loadGarageSales({
    double? lat,
    double? lng,
    double? radius,
  }) async {
    isLoading.value = true;
    error.value = '';
    try {
      final result = await _repo.getGarageSales(
        lat: lat,
        lng: lng,
        radius: radius,
      );
      garageSales.value = result;
    } catch (e) {
      error.value = '오류가 발생했습니다: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> toggleFavorite(int garageSaleId) async {
    isFavorite.value = !isFavorite.value;
    
    if (TokenStorage.accessToken == null) {
      error.value = '로그인이 필요합니다';
      isFavorite.value = !isFavorite.value;
      return;
    }
    try {
      final success = await _repo.toggleFavorite(garageSaleId);
      if (!success) {
        isFavorite.value = !isFavorite.value;
      }
    } catch (e) {
      error.value = '오류가 발생했습니다: ${e.toString()}';
      isFavorite.value = !isFavorite.value;
    }
  }

  Future<bool> deleteGarageSale(int id) async {
    isLoading.value = true;
    error.value = '';
    try {
      final success = await _repo.deleteGarageSale(id);
      if (success) {
        garageSales.removeWhere((g) => g.id == id);
        if (garageSaleDetail.value?.garageSale.id == id) {
          garageSaleDetail.value = null;
        }
      }
      isLoading.value = false;
      return success;
    } catch (e) {
      error.value = '오류가 발생했습니다: ${e.toString()}';
      isLoading.value = false;
      return false;
    }
  }

  Future<GarageSaleListResponse?> createGarageSale(Map<String, dynamic> body) async {
    isLoading.value = true;
    error.value = '';
    try {
      final result = await _repo.createGarageSale(body);
      if (result != null) {
        final listResponse = GarageSaleListResponse(
          id: result.id,
          name: result.name,
          latitude: result.latitude,
          longitude: result.longitude,
          startTime: result.startTime,
          endTime: result.endTime,
          owner: result.owner,
          productCount: result.products?.length ?? 0,
          createdAt: result.createdAt,
        );
        garageSales.insert(0, listResponse);
        isLoading.value = false;
        return listResponse;
      }
      isLoading.value = false;
      return null;
    } catch (e) {
      error.value = '오류가 발생했습니다: ${e.toString()}';
      isLoading.value = false;
      return null;
    }
  }
}
