import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:root_mobile/shared/styles/colors.dart';

class ChannelCard extends StatelessWidget {
  final String name;
  final int memberCount;
  final String? imageUrl;
  final VoidCallback? onJoin;
  final bool showJoinButton;

  const ChannelCard({
    super.key,
    required this.name,
    this.memberCount = 0,
    this.imageUrl,
    this.onJoin,
    this.showJoinButton = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors.of(context);

    return Container(
      width: 184,
      margin: EdgeInsets.only(right: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: colors.black, width: 1.5),
                left: BorderSide(color: colors.black, width: 1.5),
                right: BorderSide(color: colors.black, width: 1.5),
              ),
            ),
            child: ClipRRect(
              child: imageUrl != null
                  ? Image.network(
                      imageUrl!,
                      width: 182.5,
                      height: 107.5,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stack) => Container(
                        height: 107.5,
                        color: Colors.grey.shade300,
                        child: Icon(Icons.image_not_supported),
                      ),
                    )
                  : Container(
                      height: 107.5,
                      color: Colors.grey.shade300,
                      child: Icon(Icons.image_not_supported),
                    ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: colors.black, width: 1.5),
            ),
            child: Row(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 9.5, horizontal: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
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
                          SvgPicture.asset(
                            'assets/svgs/people_outline.svg',
                            colorFilter: ColorFilter.mode(
                              Color(0xFF656565),
                              BlendMode.srcIn,
                            ),
                          ),
                          SizedBox(width: 4),
                          Text(
                            '$memberCount members',
                            style: TextStyle(
                              fontSize: 8,
                              height: 10 / 8,
                              fontWeight: FontWeight.w400,
                              fontFamily: 'Pretendard',
                              color: const Color(0xFF656565),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (showJoinButton) ...[
                  SvgPicture.asset('assets/svgs/join_btn.svg'),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
