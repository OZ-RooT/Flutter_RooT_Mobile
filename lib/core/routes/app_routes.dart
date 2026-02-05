import 'package:get/get.dart';
import 'package:root_mobile/presentation/views/auth/signup_view.dart';
import 'package:root_mobile/presentation/views/main_page.dart';
import 'package:root_mobile/presentation/views/auth/login_view.dart';
import 'package:root_mobile/presentation/views/product/product_detail_view.dart';
import 'package:root_mobile/presentation/views/garagesale/garage_sale_detail_view.dart';

class AppRoutes {
  static const String main = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String productDetail = '/product/:id';
  static const String garageSaleDetail = '/garage-sale/:id';

  static List<GetPage> routes = [
    GetPage(
      name: main,
      page: () => const MainPage(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: login,
      page: () => LoginView(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: signup,
      page: () => SignupView(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: productDetail,
      page: () {
        final idParam = Get.parameters['id'] ?? '';
        final id = int.tryParse(idParam);
        if (id == null || id <= 0) {
          print('Warning: Invalid product ID: $idParam, using default ID 1');
          return ProductDetailView(productId: 1);
        }
        return ProductDetailView(productId: id);
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: garageSaleDetail,
      page: () {
        final idParam = Get.parameters['id'] ?? '';
        final id = int.tryParse(idParam);
        if (id == null || id <= 0) {
          print('Warning: Invalid garage sale ID: $idParam, using default ID 1');
          return GarageSaleDetailView(garageSaleId: 1);
        }
        return GarageSaleDetailView(garageSaleId: id);
      },
      transition: Transition.fadeIn,
    ),
  ];
}
