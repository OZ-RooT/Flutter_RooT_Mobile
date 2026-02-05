import 'package:flutter/material.dart';
import 'package:root_mobile/shared/styles/colors.dart';

class MapMarkerInfoCard extends StatelessWidget {
  final String ownerName;
  final String? ownerAvatarUrl;
  final String description;
  final String? imageUrl;
  final DateTime createdAt;

  const MapMarkerInfoCard({
    super.key,
    required this.ownerName,
    this.ownerAvatarUrl,
    required this.description,
    this.imageUrl,
    required this.createdAt,
  });

  String _formatTimeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays > 0) {
      return '${diff.inDays}d ago';
    } else if (diff.inHours > 0) {
      return '${diff.inHours}h ago';
    } else if (diff.inMinutes > 0) {
      return '${diff.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 25,
                height: 25,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black, width: 1),
                  color: Colors.white,
                ),
                child: ownerAvatarUrl != null
                    ? Image.network(
                        ownerAvatarUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            Icon(Icons.person, color: colors.black),
                      )
                    : Icon(Icons.person, color: colors.black),
              ),
              SizedBox(width: 7),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ownerName,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      fontFamily: 'Pretendard',
                      color: colors.black,
                      height: 1.2,
                    ),
                  ),
                  Text(
                    'root',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      fontFamily: 'Pretendard',
                      color: Color(0xFF717171),
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            description,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              fontFamily: 'Pretendard',
              color: colors.black,
              height: 1.3,
            ),
          ),
          SizedBox(height: 4),
          Text(
            _formatTimeAgo(createdAt),
            style: TextStyle(
              fontSize: 8,
              height: 1.2,
              fontWeight: FontWeight.w400,
              fontFamily: 'Pretendard',
              color: Color(0xFF696969),
            ),
          ),
          if (imageUrl != null) ...[
            SizedBox(height: 12),
            Container(
              width: double.infinity,
              height: 240,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black, width: 1.5),
              ),
              child: Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Center(
                  child: Icon(Icons.broken_image, size: 50, color: Colors.grey),
                ),
              ),
            ),
          ],
          SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'Read Full Post',
              style: TextStyle(
                fontSize: 8,
                height: 10 / 8,
                fontWeight: FontWeight.w400,
                fontFamily: 'Pretendard',
                color: Color(0xFF717171),
                decoration: TextDecoration.underline,
                decorationColor: Color(0xFF717171),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
