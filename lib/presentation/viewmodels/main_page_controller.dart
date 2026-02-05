import 'package:get/get.dart';
import '../widgets/itemtab.dart';

class MainPageController extends GetxController {
  final currentIndex = 0.obs;
  final currentTabType = ItemTabType.trade.obs;
  final isBottomNavBarVisible = true.obs;
  double _lastScrollOffset = 0.0;

  void setCurrentIndex(int index) {
    currentIndex.value = index;
  }

  void setCurrentTabType(ItemTabType tabType) {
    currentTabType.value = tabType;
  }

  void handleScroll(double offset) {
    const threshold = 10.0;
    if (offset > _lastScrollOffset + threshold) {
      isBottomNavBarVisible.value = false;
    } else if (offset < _lastScrollOffset - threshold) {
      isBottomNavBarVisible.value = true;
    }
    _lastScrollOffset = offset;
  }
}
