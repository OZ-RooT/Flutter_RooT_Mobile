import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:root_mobile/presentation/views/chat/chat_view.dart';
import 'package:root_mobile/presentation/views/community/community_view.dart';
import 'package:root_mobile/presentation/views/create/create_view.dart';
import 'package:root_mobile/presentation/views/home/home_view.dart';
import 'package:root_mobile/presentation/views/map/map_view.dart';
import 'package:root_mobile/presentation/widgets/itemtab.dart';
import 'package:root_mobile/presentation/widgets/my_app_bar.dart';
import 'package:root_mobile/presentation/widgets/my_bottom_navigation_bar.dart';
import 'package:root_mobile/presentation/viewmodels/main_page_controller.dart';

class MainPage extends StatelessWidget {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context) {
    MainPageController controller;
    try {
      controller = Get.find<MainPageController>();
    } catch (e) {
      controller = Get.put(MainPageController(), permanent: true);
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: MyAppBar(
        onTabChanged: (tabType) {
          controller.setCurrentTabType(tabType);
        },
        initialTab: controller.currentTabType.value,
      ),
      extendBody: true,
      body: NotificationListener<ScrollNotification>(
        onNotification: (ScrollNotification notification) {
          if (controller.currentIndex.value == 3 || controller.currentIndex.value == 4) {
            return false;
          }
          if (notification is ScrollUpdateNotification) {
            controller.handleScroll(notification.metrics.pixels);
          }
          return false;
        },
        child: Obx(() {
          return _buildPage(
            controller.currentIndex.value,
            controller.currentTabType.value,
          );
        }),
      ),
      bottomNavigationBar: Obx(
        () => AnimatedSlide(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          offset: controller.isBottomNavBarVisible.value
              ? Offset.zero
              : const Offset(0, 1),
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 300),
            opacity: controller.isBottomNavBarVisible.value ? 1.0 : 0.0,
            child: MyBottomNavigationBar(
              currentIndex: controller.currentIndex.value,
              onTap: (index) {
                controller.setCurrentIndex(index);
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPage(int index, ItemTabType tabType) {
    switch (index) {
      case 0:
        return HomeView(tabType: tabType);
      case 1:
        return const CommunityView();
      case 2:
        return CreateView(tabType: tabType);
      case 3:
        return MapView(tabType: tabType);
      case 4:
        return const ChatView();
      default:
        return HomeView(tabType: tabType);
    }
  }
}
