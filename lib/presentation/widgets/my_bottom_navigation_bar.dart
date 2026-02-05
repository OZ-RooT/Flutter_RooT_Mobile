import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:root_mobile/shared/styles/colors.dart';

class MyBottomNavigationBar extends StatefulWidget {
  final int currentIndex;
  final Function(int) onTap;

  const MyBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  State<MyBottomNavigationBar> createState() => _MyBottomNavigationBarState();
}

class _MyBottomNavigationBarState extends State<MyBottomNavigationBar> {
  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors.of(context);

    return SizedBox(
      height: 99,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          SizedBox(
            width: double.infinity,
            child: SvgPicture.asset(
              'assets/svgs/navbar_background.svg',
              fit: BoxFit.fill,
            ),
          ),
          SafeArea(
            top: false,
            child: SizedBox(
              height: 70,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _buildNavItem(
                    icon: 'home',
                    index: 0,
                    colors: colors,
                    color: colors.lightGreen,
                  ),
                  const SizedBox(width: 26),
                  _buildNavItem(
                    icon: 'community',
                    index: 1,
                    colors: colors,
                    color: colors.lightYellow,
                  ),
                  const SizedBox(width: 26),
                  _buildNavItem(
                    icon: 'plus',
                    index: 2,
                    colors: colors,
                    color: colors.lightPink,
                  ),
                  const SizedBox(width: 26),
                  _buildNavItem(
                    icon: 'map',
                    index: 3,
                    colors: colors,
                    color: colors.lightBlue,
                  ),
                  const SizedBox(width: 26),
                  _buildNavItem(
                    icon: 'chatting',
                    index: 4,
                    colors: colors,
                    color: colors.lightOrange,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required String icon,
    required int index,
    required ThemeColors colors,
    required Color color,
  }) {
    final isSelected = widget.currentIndex == index;
    return GestureDetector(
      onTap: () => widget.onTap(index),
      behavior: HitTestBehavior.opaque,
      child: isSelected
          ? Transform.translate(
              offset: const Offset(0, 15),
              child: SizedBox(
                width: 70,
                height: 70,
                child: OverflowBox(
                  maxWidth: double.infinity,
                  maxHeight: double.infinity,
                  alignment: Alignment.center,
                  child: SvgPicture.asset('assets/svgs/${icon}_big.svg'),
                ),
              ),
            )
          : Transform.translate(
              offset: const Offset(0, 20),
              child: Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: color),
                child: SvgPicture.asset('assets/svgs/$icon.svg'),
              ),
            ),
    );
  }
}
