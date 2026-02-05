import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:root_mobile/shared/styles/colors.dart';

class MyChannelCard extends StatelessWidget {
  final String name;
  final int memberCount;
  final String? imageUrl;
  final VoidCallback? onTap;

  const MyChannelCard({
    super.key,
    required this.name,
    this.memberCount = 0,
    this.imageUrl,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(right: 12),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: colors.black, width: 1.5),
              ),
              child: ClipRRect(
                child: imageUrl != null
                    ? Image.network(
                        imageUrl!,
                        width: 45.5,
                        height: 41.5,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) => Container(
                          width: 45.5,
                          height: 41.5,
                          color: Colors.grey.shade300,
                          child: Icon(Icons.image_not_supported, size: 24),
                        ),
                      )
                    : Container(
                        width: 45.5,
                        height: 41.5,
                        color: Colors.grey.shade300,
                        child: Icon(Icons.image_not_supported, size: 24),
                      ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: colors.black, width: 1.5),
                  right: BorderSide(color: colors.black, width: 1.5),
                  bottom: BorderSide(color: colors.black, width: 1.5),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 6.5, horizontal: 9.5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: 14,
                        height: 17 / 14,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'Pretendard',
                        color: colors.black,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Row(
                      children: [
                        SvgPicture.asset('assets/svgs/people.svg'),
                        SizedBox(width: 4),
                        Text(
                          '$memberCount Members',
                          style: TextStyle(
                            fontSize: 8,
                            height: 10 / 8,
                            fontFamily: 'Pretendard',
                            fontWeight: FontWeight.w400,
                            color: colors.black,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
