import 'product_list_response.dart';

class PageProductListResponse {
  final int totalPages;
  final int totalElements;
  final int size;
  final List<ProductListResponse> content;
  final int number;
  final bool first;
  final int numberOfElements;
  final bool last;
  final bool empty;

  PageProductListResponse({
    required this.totalPages,
    required this.totalElements,
    required this.size,
    required this.content,
    required this.number,
    required this.first,
    required this.numberOfElements,
    required this.last,
    required this.empty,
  });

  factory PageProductListResponse.fromJson(Map<String, dynamic> json) {
    return PageProductListResponse(
      totalPages: json['totalPages'] ?? 1,
      totalElements: json['totalElements'] ?? 0,
      size: json['size'] ?? 20,
      content: json['content'] != null
          ? (json['content'] as List)
              .map((e) => ProductListResponse.fromJson(e))
              .toList()
          : [],
      number: json['number'] ?? 0,
      first: json['first'] ?? true,
      numberOfElements: json['numberOfElements'] ?? 0,
      last: json['last'] ?? true,
      empty: json['empty'] ?? false,
    );
  }
}
