import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:root_mobile/shared/styles/colors.dart';

class UsedItemCard extends StatelessWidget {
  final String title;
  final double price;
  final Image image;
  final DateTime postedDate;
  final double? sale;
  final VoidCallback? onTap;
  final bool isFavorite;
  final VoidCallback? onFavoriteTap;

  const UsedItemCard({
    super.key,
    required this.title,
    required this.price,
    required this.image,
    required this.postedDate,
    this.sale,
    this.onTap,
    this.isFavorite = false,
    this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors.of(context);

    Widget card = Stack(
      clipBehavior: Clip.none,
      children: [
        SizedBox(
          width: 123,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 123,
                height: 123,
                child: Stack(
                  children: [
                    Container(
                      width: 123,
                      height: 123,
                      color: Colors.grey.shade300,
                    ),
                    FittedBox(fit: BoxFit.cover, child: image),
                  ],
                ),
              ),
              const SizedBox(height: 7),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  height: 14 / 12,
                  fontFamily: 'Pretendard',
                  fontWeight: FontWeight.w400,
                  color: colors.black,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _formatPostedDate(postedDate),
                style: const TextStyle(
                  fontSize: 8,
                  fontFamily: 'Pretendard',
                  height: 10 / 8,
                  color: Color(0xFF656565),
                ),
              ),
              if (sale != null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          _priceText(sale!),
                          style: TextStyle(
                            fontSize: 14,
                            height: 26 / 14,
                            fontFamily: 'Pretendard',
                            fontWeight: FontWeight.w600,
                            color: colors.black,
                          ),
                        ),
                        const SizedBox(width: 2.55),
                        Text(
                          _priceText(price),
                          style: TextStyle(
                            fontSize: 8,
                            height: 10 / 8,
                            fontFamily: 'Pretendard',
                            fontWeight: FontWeight.w300,
                            color: Color(0xFF575757),
                            decoration: TextDecoration.lineThrough,
                            decorationColor: Color(0xFF575757),
                            decorationThickness: 1,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${(((price - sale!) / price) * 100).round()}%',
                      style: TextStyle(
                        fontSize: 14,
                        height: 26 / 14,
                        fontFamily: 'Pretendard',
                        fontWeight: FontWeight.w800,
                        color: colors.lightPink,
                      ),
                    ),
                  ],
                ),
              if (sale == null)
                Text(
                  _priceText(price),
                  style: TextStyle(
                    fontSize: 14,
                    height: 26 / 14,
                    fontFamily: 'Pretendard',
                    fontWeight: FontWeight.w600,
                    color: colors.black,
                  ),
                ),
            ],
          ),
        ),

        Positioned(
          left: 101,
          top: 10,
          child: GestureDetector(
            onTap: () {
              if (onFavoriteTap != null) {
                onFavoriteTap!();
              }
            },
            behavior: HitTestBehavior.opaque,
            child: isFavorite
                ? Stack(
                    alignment: Alignment.center,
                    children: [
                      SvgPicture.asset(
                        'assets/svgs/heart_fill.svg',
                        colorFilter: ColorFilter.mode(
                          colors.black,
                          BlendMode.srcIn,
                        ),
                        width: 14.63,
                        height: 13.5,
                      ),
                      SvgPicture.asset(
                        'assets/svgs/heart_fill.svg',
                        colorFilter: ColorFilter.mode(
                          colors.lightGreen,
                          BlendMode.srcIn,
                        ),
                        width: 14,
                        height: 12.5,
                      ),
                    ],
                  )
                : SvgPicture.asset(
                    'assets/svgs/heart.svg',
                    width: 14.63,
                    height: 13.5,
                  ),
          ),
        ),

        if (sale != null)
          Positioned(
            left: -12,
            top: 3,
            child: Transform.rotate(
              angle: -26.63 * math.pi / 180,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                decoration: BoxDecoration(color: colors.lightPink),
                child: Text(
                  'SALE!',
                  style: TextStyle(
                    fontSize: 12,
                    height: 14 / 12,
                    fontFamily: 'Pretendard',
                    fontWeight: FontWeight.w800,
                    color: colors.black,
                  ),
                ),
              ),
            ),
          ),
      ],
    );

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: card);
    }

    return card;
  }

  String _priceText(double price) {
    if (price % 1 == 0) {
      return '\$${price.toInt()}';
    }
    return '\$${price.toStringAsFixed(2)}';
  }

  String _formatPostedDate(DateTime posted) {
    final now = DateTime.now();
    final diff = now.difference(posted);

    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';

    final weeks = diff.inDays ~/ 7;
    if (weeks < 4) return '${weeks}w ago';

    final months = diff.inDays ~/ 30;
    if (months < 12) return '${months}mo ago';

    final years = diff.inDays ~/ 365;
    return '${years}y ago';
  }
}
