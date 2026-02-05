import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:root_mobile/core/routes/app_routes.dart';
import 'package:root_mobile/presentation/viewmodels/auth/auth_controller.dart';
import 'package:root_mobile/presentation/viewmodels/main_page_controller.dart';
import 'package:root_mobile/presentation/widgets/itemtab.dart';
import 'package:root_mobile/shared/styles/colors.dart';

class MyAppBar extends StatefulWidget implements PreferredSizeWidget {
  final Function(ItemTabType)? onTabChanged;
  final ItemTabType initialTab;

  const MyAppBar({
    super.key,
    this.onTabChanged,
    this.initialTab = ItemTabType.trade,
  });

  @override
  Size get preferredSize => const Size.fromHeight(100);

  @override
  State<MyAppBar> createState() => _MyAppBarState();
}

class _MyAppBarState extends State<MyAppBar> {
  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors.of(context);

    return Container(
      color: Colors.transparent,
      height: 160,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 0,
            child: Container(
              width: MediaQuery.of(context).size.width,
              height: 40,
              color: colors.black,
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 33,
            height: 87,
            child: IgnorePointer(
              child: SvgPicture.asset(
                'assets/svgs/appbar_background.svg',
                fit: BoxFit.fill,
              ),
            ),
          ),
          SafeArea(
            child: Container(
              color: Colors.transparent,
              height: 42,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Center(
                    child: SvgPicture.asset('assets/svgs/logo.svg', height: 42),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GestureDetector(
                          onTap: () {},
                          child: SvgPicture.asset('assets/svgs/search.svg'),
                        ),
                        const SizedBox(width: 16),
                        GestureDetector(
                          onTap: () {},
                          child: SvgPicture.asset('assets/svgs/alarm.svg'),
                        ),
                        const SizedBox(width: 16),
                        GestureDetector(
                          onTap: () {
                            _showLogoutDialog(context, colors);
                          },
                          child: SvgPicture.asset('assets/svgs/profile.svg'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Obx(() {
            try {
              final controller = Get.find<MainPageController>();
              if (controller.currentIndex.value == 1 ||
                  controller.currentIndex.value == 4) {
                return const SizedBox.shrink();
              }
            } catch (e) {
              // Ignore if controller is not found
            }
            return Positioned(
              left: 0,
              right: 0,
              top: 99,
              child: Itemtab(
                initialTab: widget.initialTab,
                onTabChanged: (tab) {
                  widget.onTabChanged?.call(tab);
                },
              ),
            );
          }),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, ThemeColors colors) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            '로그아웃',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              fontFamily: 'Pretendard',
              color: colors.black,
            ),
          ),
          content: Text(
            '로그아웃 하시겠습니까?',
            style: TextStyle(
              fontSize: 14,
              fontFamily: 'Pretendard',
              color: colors.black,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                '취소',
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: 'Pretendard',
                  color: Colors.grey.shade600,
                ),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                try {
                  final authController = Get.find<AuthController>();
                  await authController.logout();
                  Get.offAllNamed(AppRoutes.login);
                } catch (e) {
                  final authController = Get.put(AuthController());
                  await authController.logout();
                  Get.offAllNamed(AppRoutes.login);
                }
              },
              child: Text(
                '로그아웃',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Pretendard',
                  color: colors.black,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
