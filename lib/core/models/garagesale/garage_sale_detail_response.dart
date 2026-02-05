import 'garage_sale_list_response.dart';
import '../product/product_list_response.dart';

class GarageSaleDetailResponse {
  final GarageSaleListResponse garageSale;
  final List<ProductListResponse> products;
  final PageInfo pageInfo;

  GarageSaleDetailResponse({
    required this.garageSale,
    required this.products,
    required this.pageInfo,
  });

  factory GarageSaleDetailResponse.fromJson(Map<String, dynamic> json) {
    return GarageSaleDetailResponse(
      garageSale: GarageSaleListResponse.fromJson(json['garageSale'] ?? {}),
      products: json['products'] != null
          ? (json['products'] as List)
              .map((e) => ProductListResponse.fromJson(e))
              .toList()
          : [],
      pageInfo: PageInfo.fromJson(json['pageInfo'] ?? {}),
    );
  }
}

class PageInfo {
  final int currentPage;
  final int totalPages;
  final int totalElements;
  final bool hasNext;

  PageInfo({
    required this.currentPage,
    required this.totalPages,
    required this.totalElements,
    required this.hasNext,
  });

  factory PageInfo.fromJson(Map<String, dynamic> json) {
    return PageInfo(
      currentPage: json['currentPage'] ?? 1,
      totalPages: json['totalPages'] ?? 1,
      totalElements: json['totalElements'] ?? 0,
      hasNext: json['hasNext'] ?? false,
    );
  }
}
