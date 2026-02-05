import 'package:flutter/material.dart';
import 'package:root_mobile/shared/styles/colors.dart';

enum GarageSaleRating { sprout, tree, root }

class GarageSaleCard extends StatelessWidget {
  final String title;
  final String ownerName;
  final GarageSaleRating rating;
  final String imageUrl;
  final String description;
  final String ownerAvatarUrl;
  final VoidCallback? onTap;

  const GarageSaleCard({
    super.key,
    required this.title,
    required this.ownerName,
    required this.rating,
    required this.imageUrl,
    required this.description,
    required this.ownerAvatarUrl,
    this.onTap,
  });

  String get _ratingLabel {
    return rating.name.substring(0, 1).toUpperCase() + rating.name.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors.of(context);

    Color getBackgroundColor() {
      switch (rating) {
        case GarageSaleRating.root:
          return colors.lightGreen;
        case GarageSaleRating.tree:
          return colors.lightPink;
        case GarageSaleRating.sprout:
          return colors.black;
      }
    }

    Color getTextColor() {
      switch (rating) {
        case GarageSaleRating.sprout:
          return colors.white;
        default:
          return colors.black;
      }
    }

    Color getReadMoreColor() {
      switch (rating) {
        case GarageSaleRating.sprout:
          return colors.lightPink;
        case GarageSaleRating.tree:
          return colors.lightGreen;
        case GarageSaleRating.root:
          return colors.lightPink;
      }
    }

    Color getRatingColor() {
      switch (rating) {
        case GarageSaleRating.root:
          return colors.lightGreen;
        case GarageSaleRating.tree:
          return colors.lightPink;
        case GarageSaleRating.sprout:
          return Color(0xFFC0C0C0);
      }
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 304,
        height: 302,
        decoration: BoxDecoration(
          border: Border.all(color: colors.black, width: 2.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 304,
              height: 45,
              color: colors.black,
              padding: const EdgeInsets.only(left: 11, top: 10, bottom: 10),
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: colors.white, width: 1.0),
                    ),
                    child: Image.network(
                      ownerAvatarUrl,
                      width: 24,
                      height: 24,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) {
                          return child;
                        }
                        return Container(
                          width: 24,
                          height: 24,
                          color: Colors.grey.shade300,
                        );
                      },
                      errorBuilder: (context, error, stack) => Container(
                        width: 24,
                        height: 24,
                        color: colors.black,
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.person,
                          color: colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ownerName,
                        style: TextStyle(
                          color: colors.white,
                          fontSize: 12,
                          height: 14 / 12,
                          fontWeight: FontWeight.w500,
                          fontFamily: 'Pretendard',
                        ),
                      ),
                      Text(
                        _ratingLabel,
                        style: TextStyle(
                          color: getRatingColor(),
                          fontSize: 8,
                          height: 10 / 8,
                          fontWeight: FontWeight.w400,
                          fontFamily: 'Pretendard',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            AspectRatio(
              aspectRatio: 304 / 181,
              child: Image.network(
                imageUrl,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) {
                    return child;
                  }
                  return Container(color: Colors.grey.shade300);
                },
                errorBuilder: (context, error, stack) => Container(
                  color: Colors.grey.shade300,
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.image_not_supported,
                    color: Colors.grey,
                  ),
                ),
              ),
            ),
            Container(
              width: 304,
              height: 74,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              color: getBackgroundColor(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: getTextColor(),
                      fontSize: 18,
                      height: 21 / 18,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Pretendard',
                    ),
                  ),
                  const SizedBox(height: 2),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final textStyle = TextStyle(
                        color: getTextColor(),
                        fontSize: 12,
                        height: 14 / 12,
                        fontWeight: FontWeight.w300,
                        fontFamily: 'Pretendard',
                      );

                      final readMoreText = " ... Read more";
                      final readMoreStyle = TextStyle(
                        color: getReadMoreColor(),
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        height: 14 / 12,
                        fontFamily: 'Pretendard',
                      );

                      final originalPainter = TextPainter(
                        text: TextSpan(text: description, style: textStyle),
                        maxLines: 2,
                        textDirection: TextDirection.ltr,
                      );
                      originalPainter.layout(maxWidth: constraints.maxWidth);

                      final isOverflow = originalPainter.didExceedMaxLines;
                      String displayText = description;

                      if (isOverflow) {
                        int low = 0;
                        int high = description.length;

                        while (low < high) {
                          final mid = (low + high + 1) ~/ 2;
                          final testText = description.substring(0, mid);
                          final testPainter = TextPainter(
                            text: TextSpan(
                              text: testText + readMoreText,
                              style: textStyle,
                              children: [
                                TextSpan(
                                  text: "Read more",
                                  style: readMoreStyle,
                                ),
                              ],
                            ),
                            maxLines: 2,
                            textDirection: TextDirection.ltr,
                          );
                          testPainter.layout(maxWidth: constraints.maxWidth);

                          if (!testPainter.didExceedMaxLines) {
                            low = mid;
                          } else {
                            high = mid - 1;
                          }
                        }

                        displayText = description.substring(0, low);
                      }

                      return RichText(
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        text: TextSpan(
                          style: textStyle,
                          children: [
                            TextSpan(text: displayText),
                            if (isOverflow) ...[
                              const TextSpan(text: " ... "),
                              TextSpan(text: "Read more", style: readMoreStyle),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
