import 'package:flutter/widgets.dart';
import 'package:root_mobile/shared/styles/colors.dart';

class Tag extends StatelessWidget {
  final String name;
  final bool isSelected;
  final VoidCallback? onTap;
  final Image? image;
  final Color? selectedColor;
  final bool isCommunity;

  const Tag({
    super.key,
    required this.name,
    required this.isSelected,
    this.image,
    this.onTap,
    this.selectedColor,
    this.isCommunity = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors.of(context);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (image != null)
            Container(
              width: isCommunity ? 27.5 : 31.5,
              height: isCommunity ? 23.5 : 28.5,
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: colors.black, width: 1),
                  left: BorderSide(color: colors.black, width: 1),
                  bottom: BorderSide(color: colors.black, width: 1),
                ),
              ),
              clipBehavior: Clip.hardEdge,
              child: SizedBox(
                width: isCommunity ? 27.5 : 31.5,
                height: isCommunity ? 23.5 : 28.5,
                child: FittedBox(fit: BoxFit.fill, child: image!),
              ),
            ),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: isCommunity ? 9.5 : 10.5,
              vertical: isCommunity ? 4.5 : 5.5,
            ),
            decoration: BoxDecoration(
              color: (isSelected
                  ? (selectedColor ?? colors.lightYellow)
                  : colors.white),
              border: Border.all(color: colors.black, width: 1),
            ),
            child: Text(
              name,
              style: TextStyle(
                fontSize: isCommunity ? 12 : 14,
                height: isCommunity ? 14 / 12 : 15.51 / 14,
                fontFamily: 'Pretendard',
                fontWeight: FontWeight.w400,
                color: colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
