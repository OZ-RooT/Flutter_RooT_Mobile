import 'package:flutter/widgets.dart';
import 'package:flutter_svg/svg.dart';
import 'package:root_mobile/shared/styles/colors.dart';

class Badge extends StatelessWidget {
  final String name;

  const Badge({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors.of(context);

    return Stack(
      children: [
        SvgPicture.asset('assets/svgs/badge_background.svg'),
        Positioned.fill(
          child: Center(
            child: Text(
              name,
              style: TextStyle(
                fontSize: 16,
                height: 22 / 16,
                wordSpacing: 0.0,
                fontFamily: 'Pretendard',
                fontWeight: FontWeight.w700,
                color: colors.black,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }
}
