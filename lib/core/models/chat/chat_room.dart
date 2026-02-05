class ChatRoom {
  final int id;
  final int productId;
  final String productTitle;
  final int sellerId;
  final String sellerName;
  final String? sellerUserType;
  final int buyerId;
  final String buyerName;
  final String? buyerUserType;
  final DateTime createdAt;
  final String? lastMessage;
  final DateTime? lastMessageTime;
  final int unreadCount;

  ChatRoom({
    required this.id,
    required this.productId,
    required this.productTitle,
    required this.sellerId,
    required this.sellerName,
    this.sellerUserType,
    required this.buyerId,
    required this.buyerName,
    this.buyerUserType,
    required this.createdAt,
    this.lastMessage,
    this.lastMessageTime,
    this.unreadCount = 0,
  });

  factory ChatRoom.fromJson(Map<String, dynamic> json) {
    return ChatRoom(
      id: json['id'],
      productId: json['productId'],
      productTitle: json['productTitle'] ?? '',
      sellerId: json['sellerId'],
      sellerName: json['sellerName'] ?? '',
      sellerUserType: json['sellerUserType'],
      buyerId: json['buyerId'],
      buyerName: json['buyerName'] ?? '',
      buyerUserType: json['buyerUserType'],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      lastMessage: json['lastMessage'],
      lastMessageTime: json['lastMessageTime'] != null
          ? DateTime.parse(json['lastMessageTime'])
          : null,
      unreadCount: json['unreadCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'productTitle': productTitle,
      'sellerId': sellerId,
      'sellerName': sellerName,
      'sellerUserType': sellerUserType,
      'buyerId': buyerId,
      'buyerName': buyerName,
      'buyerUserType': buyerUserType,
      'createdAt': createdAt.toIso8601String(),
      'lastMessage': lastMessage,
      'lastMessageTime': lastMessageTime?.toIso8601String(),
      'unreadCount': unreadCount,
    };
  }

  String getOtherUserName(int currentUserId) {
    return currentUserId == sellerId ? buyerName : sellerName;
  }


  int getOtherUserId(int currentUserId) {
    return currentUserId == sellerId ? buyerId : sellerId;
  }
}
