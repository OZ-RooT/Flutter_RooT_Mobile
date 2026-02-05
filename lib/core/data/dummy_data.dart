import '../models/product/product_list_response.dart';
import '../models/product/product_response.dart';
import '../models/garagesale/garage_sale_list_response.dart';
import '../models/garagesale/garage_sale_detail_response.dart';
import '../models/community/community_response.dart' as community;
import '../models/community/community_list_response.dart';
import '../models/community/community_post_response.dart';
import '../models/community/community_post_list_response.dart';
import '../models/community/community_comment_response.dart';
import '../models/community/community_comment_list_response.dart';
import '../models/community/author_info.dart';
import '../models/community/reaction_count.dart';
import '../models/community/page_community_list_response.dart';
import '../models/community/page_community_post_list_response.dart';
import '../models/community/page_community_comment_list_response.dart';

class DummyData {
  static final List<Map<String, dynamic>> _productData = [
    {
      'title': 'Black Hoodie',
      'price': 15,
      'description': 'Perfect condition black hoodie.',
      'body': 'This is a high-quality black hoodie in excellent condition.',
      'sellerName': 'John Doe',
      'location': '252 Drummond St, Carlton VIC 3053 AU',
      'tags': ['#Fashion', '#Streetwear', '#Clothing'],
      'sale': 12.0,
    },
    {
      'title': 'QUICK SALE!',
      'price': 10,
      'description': 'Quick sale item!',
      'body': 'This item is on quick sale.',
      'sellerName': 'Jane Smith',
      'location': '123 Collins St, Melbourne VIC 3000 AU',
      'tags': ['#Sale', '#Electronics', '#Tech'],
      'sale': 8.0,
    },
    {
      'title': 'Wired Earphones',
      'price': 6,
      'description': 'High-quality wired earphones.',
      'body': 'These wired earphones provide excellent sound quality.',
      'sellerName': 'Mike Johnson',
      'location': '456 Swanston St, Melbourne VIC 3000 AU',
      'tags': ['#Electronics', '#Audio', '#Tech'],
    },
    {
      'title': 'Old Camera',
      'price': 120,
      'description': 'Vintage camera in working condition.',
      'body': 'This vintage camera is still in working condition.',
      'sellerName': 'Sarah Williams',
      'location': '789 Bourke St, Melbourne VIC 3000 AU',
      'tags': ['#Vintage', '#Camera', '#Photography'],
    },
    {
      'title': 'Vintage Lamp',
      'price': 45,
      'description': 'Beautiful vintage lamp.',
      'body': 'This vintage lamp adds character to any room.',
      'sellerName': 'David Brown',
      'location': '321 Flinders St, Melbourne VIC 3000 AU',
      'tags': ['#Vintage', '#Interior', '#Furniture'],
    },
    {
      'title': 'Mechanical Keyboard',
      'price': 80,
      'description': 'Mechanical keyboard with RGB lighting.',
      'body': 'This mechanical keyboard features RGB lighting.',
      'sellerName': 'Emily Davis',
      'location': '654 Elizabeth St, Melbourne VIC 3000 AU',
      'tags': ['#Tech', '#Keyboard', '#Gaming'],
    },
    {
      'title': 'Gaming Mouse',
      'price': 30,
      'description': 'High-precision gaming mouse.',
      'body': 'This gaming mouse offers high precision.',
      'sellerName': 'Chris Wilson',
      'location': '987 La Trobe St, Melbourne VIC 3000 AU',
      'tags': ['#Gaming', '#Tech', '#Electronics'],
    },
    {
      'title': 'Monitor Stand',
      'price': 20,
      'description': 'Adjustable monitor stand.',
      'body': 'This adjustable monitor stand helps improve ergonomics.',
      'sellerName': 'Lisa Anderson',
      'location': '147 Russell St, Melbourne VIC 3000 AU',
      'tags': ['#Furniture', '#Tech', '#Office'],
    },
    {
      'title': 'USB Hub',
      'price': 15,
      'description': 'Multi-port USB hub.',
      'body': 'This USB hub provides multiple ports.',
      'sellerName': 'Tom Martinez',
      'location': '258 King St, Melbourne VIC 3000 AU',
      'tags': ['#Tech', '#Electronics', '#Accessories'],
    },
    {
      'title': 'Desk Mat',
      'price': 12,
      'description': 'Large desk mat.',
      'body': 'This large desk mat provides a comfortable surface.',
      'sellerName': 'Amy Taylor',
      'location': '369 Queen St, Melbourne VIC 3000 AU',
      'tags': ['#Office', '#Accessories', '#Furniture'],
    },
  ];

  static final List<Map<String, dynamic>> _garageSaleData = [
    {
      'name': 'HUGE Garage Sale',
      'ownerName': 'Emily Wilson',
      'location': '252 Drummond St, Carlton VIC 3053 AU',
      'description': 'We\'re clearing out a wide variety of gently used items, all in great condition and priced to sell. From household goods and everyday essentials to furniture and unique finds, there\'s something for everyone. Each item is honestly listed with clear details and fair pricing. First come, first served — don\'t miss out on these great deals.',
      'tags': ['#Furniture', '#Clothes', '#Good Condition'],
      'productTitles': ['Vintage Lamp', 'Coffee Table', 'Bookshelf', 'Dining Chairs', 'Wall Art'],
      'productCount': 15,
      'rating': 75,
    },
    {
      'name': 'Spring Cleaning Sale',
      'ownerName': 'Olivia Martin',
      'location': '123 Collins St, Melbourne VIC 3000 AU',
      'description': 'Spring cleaning time! Selling quality items that we no longer need. Everything is in excellent condition and ready for a new home. Great prices on furniture, electronics, and home decor. Come check out our selection!',
      'tags': ['#Electronics', '#Home Decor', '#Appliances'],
      'productTitles': ['Sofa Set', 'TV Stand', 'Kitchen Appliances', 'Bed Frame', 'Mirror'],
      'productCount': 20,
      'rating': 100,
    },
    {
      'name': 'Moving Out Sale',
      'ownerName': 'Sarah Johnson',
      'location': '456 Swanston St, Melbourne VIC 3000 AU',
      'description': 'Moving out sale! Everything must go. We have a fantastic collection of items including furniture, appliances, and household goods. All items are in good working condition. Prices are negotiable for multiple purchases.',
      'tags': ['#Office', '#Storage', '#Furniture'],
      'productTitles': ['Desk', 'Office Chair', 'Storage Boxes', 'Plant Stand', 'Rug'],
      'productCount': 10,
      'rating': 50,
    },
  ];

  static Map<String, dynamic> getProductData(int id) {
    final validId = id > 0 ? id : 1;
    final normalizedId = validId > 0 && validId <= _productData.length
        ? validId
        : ((validId - 1) % _productData.length) + 1;
    return _productData[normalizedId - 1];
  }

  static Map<String, dynamic> getGarageSaleData(int id) {
    final normalizedId = id > 0 && id <= _garageSaleData.length
        ? id
        : ((id - 1) % _garageSaleData.length) + 1;
    return _garageSaleData[normalizedId - 1];
  }

  static ProductResponse getDummyProductResponse(int id) {
    final validId = id > 0 ? id : 1;
    final data = getProductData(validId);
    final normalizedId = validId > 0 && validId <= _productData.length
        ? validId
        : ((validId - 1) % _productData.length) + 1;
    final title = data['title'] as String;
    final isBlackHoodie = title.toLowerCase().replaceAll(' ', '') == 'blackhoodie';

    return ProductResponse(
      id: validId,
      seller: SellerInfo(
        id: validId,
        name: data['sellerName'] as String,
        profileImageUrl: null,
        rating: null,
      ),
      title: title,
      price: (data['price'] as int) + ((validId % 5) * 5).toDouble(),
      description: data['description'] as String,
      body: data['body'] as String,
      type: 0,
      garageSaleId: null,
      imageUrls: isBlackHoodie
          ? ['assets/images/thumbnail.png']
          : List.generate(
              3,
              (index) {
                final imageId = (title.hashCode.abs() + validId * 100 + index) % 1000;
                return 'https://picsum.photos/400/400?random=$imageId';
              },
            ),
      sale: data['sale'] != null
          ? (data['sale'] as num).toDouble()
          : (normalizedId % 2 == 0
              ? (((data['price'] as int) + ((validId % 5) * 5)) * 0.8).toDouble()
              : null),
      createdAt: DateTime.now().subtract(Duration(days: validId % 7)),
      location: data['location'] as String,
      tags: List<String>.from(data['tags'] as List),
    );
  }

  static ProductListResponse getDummyProductListResponse(int id) {
    final validId = id > 0 ? id : 1;
    final data = getProductData(validId);
    final basePrice = (data['price'] as num).toDouble();
    final salePrice = data['sale'] != null
        ? (data['sale'] as num).toDouble()
        : (id % 2 == 0 ? basePrice * 0.8 : null);

    final title = data['title'] as String;
    final thumbnailUrl = title.toLowerCase().replaceAll(' ', '') == 'blackhoodie'
        ? 'assets/images/thumbnail.png'
        : () {
            final imageId = (title.hashCode.abs() + validId * 100) % 1000;
            return 'https://picsum.photos/200/200?random=$imageId';
          }();
    
    return ProductListResponse(
      id: validId,
      title: title,
      price: basePrice,
      description: data['description'] as String,
      type: 0,
      thumbnailUrl: thumbnailUrl,
      sale: salePrice,
      createdAt: DateTime.now().subtract(Duration(days: validId % 7)),
      seller: SellerInfo(
        id: validId,
        name: data['sellerName'] as String,
        profileImageUrl: null,
        rating: null,
      ),
      tags: List<String>.from(data['tags'] as List),
    );
  }

  static List<ProductListResponse> getDummyProductList({int? limit}) {
    final count = limit ?? _productData.length;
    return List.generate(
      count > _productData.length ? _productData.length : count,
      (index) => getDummyProductListResponse(index + 1),
    );
  }

  static GarageSaleDetailResponse getDummyGarageSaleDetail(int id) {
    final now = DateTime.now();
    final data = getGarageSaleData(id);

    final garageSale = GarageSaleListResponse(
      id: id,
      name: data['name'] as String,
      latitude: -37.8136 + (id * 0.01),
      longitude: 144.9631 + (id * 0.01),
      startTime: now.add(Duration(days: 1)),
      endTime: now.add(Duration(days: 3)),
      owner: OwnerInfo(
        id: id,
        name: data['ownerName'] as String,
        profileImageUrl: null,
        rating: data['rating'] as int,
      ),
      productCount: data['productCount'] as int,
      createdAt: now.subtract(Duration(days: id % 7)),
      location: data['location'] as String,
      description: data['description'] as String,
      tags: List<String>.from(data['tags'] as List),
      imageUrl: 'https://picsum.photos/400/400?random=${100 + id}',
      imageUrls: List.generate(
        4,
        (index) => 'https://picsum.photos/400/400?random=${100 + id + index}',
      ),
    );

    final productTitles = List<String>.from(data['productTitles'] as List);
    final products = List.generate(productTitles.length, (index) {
      final productId = (id * 100) + index + 1;
      final basePrice = ((index + 1) * 20).toDouble();
      final salePrice = index % 2 == 0 ? basePrice * 0.8 : null;
      return ProductListResponse(
        id: productId,
        title: productTitles[index],
        price: basePrice,
        description: '${productTitles[index]} description for garage sale $id',
        type: 1,
        thumbnailUrl: 'https://picsum.photos/${200 + productId}',
        sale: salePrice,
        createdAt: now.subtract(Duration(days: index)),
        seller: SellerInfo(
          id: id,
          name: data['ownerName'] as String,
          profileImageUrl: null,
          rating: data['rating'] as int,
        ),
      );
    });

    return GarageSaleDetailResponse(
      garageSale: garageSale,
      products: products,
      pageInfo: PageInfo(
        currentPage: 1,
        totalPages: 1,
        totalElements: productTitles.length,
        hasNext: false,
      ),
    );
  }

  static List<GarageSaleListResponse> getDummyGarageSaleList({int? limit}) {
    final now = DateTime.now();
    final count = limit ?? _garageSaleData.length;
    return List.generate(
      count > _garageSaleData.length ? _garageSaleData.length : count,
      (index) {
        final id = index + 1;
        final data = getGarageSaleData(id);
        return GarageSaleListResponse(
          id: id,
          name: data['name'] as String,
          latitude: -37.8136 + (id * 0.01),
          longitude: 144.9631 + (id * 0.01),
          startTime: now.add(Duration(days: 1)),
          endTime: now.add(Duration(days: 3)),
          owner: OwnerInfo(
            id: id,
            name: data['ownerName'] as String,
            profileImageUrl: null,
            rating: data['rating'] as int,
          ),
          productCount: data['productCount'] as int,
          createdAt: now.subtract(Duration(days: id % 7)),
          location: data['location'] as String,
          description: data['description'] as String,
          tags: List<String>.from(data['tags'] as List),
          imageUrl: 'https://picsum.photos/400/400?random=${100 + id}',
          imageUrls: List.generate(
            4,
            (index) => 'https://picsum.photos/400/400?random=${100 + id + index}',
          ),
        );
      },
    );
  }

  static String _getDummyCommunityName(int id) {
    final names = {
      1: 'All about Parrot',
      2: 'The Space',
      3: 'Just MOVE',
      4: 'Snap Crew',
      5: 'Home Cafe',
      6: 'Bookstagram',
      7: 'DIY',
      8: 'Fitness',
      9: 'Food',
      10: 'Photography',
      11: 'Art & Design',
      12: 'Music Lovers',
      13: 'Travel Stories',
      14: 'Tech Talk',
      15: 'Gaming Hub',
      16: 'Movie Club',
      17: 'Fashion Forward',
      18: 'Nature & Outdoors',
      19: 'Cooking Together',
      20: 'Study Group',
      21: 'Pet Care',
      22: 'Gardening',
      23: 'Yoga & Meditation',
      24: 'Running Club',
      25: 'Cycling',
      26: 'Swimming',
      27: 'Tennis',
      28: 'Basketball',
      29: 'Soccer',
      30: 'Baseball',
      31: 'Volleyball',
      32: 'Golf',
      33: 'Hiking',
      34: 'Camping',
      35: 'Fishing',
      36: 'Surfing',
      37: 'Skiing',
      38: 'Skateboarding',
      39: 'Dancing',
      40: 'Singing',
      41: 'Writing',
      42: 'Poetry',
      43: 'Painting',
      44: 'Drawing',
      45: 'Sculpture',
      46: 'Pottery',
      47: 'Knitting',
      48: 'Sewing',
      49: 'Quilting',
      50: 'Embroidery',
    };
    final nameList = names.values.toList();
    return names[id] ?? nameList[id % nameList.length];
  }

  static List<String> _getDummyCommunityTags(int id) {
    final tagsMap = {
      1: ['#Parrot', '#Bird', '#Pet'],
      2: ['#Space', '#Astronomy', '#Science'],
      3: ['#Fitness', '#Exercise', '#Health'],
      4: ['#Photography', '#Photo', '#Camera'],
      5: ['#HomeCafe', '#Coffee', '#Cafe'],
      6: ['#Bookstagram', '#Book', '#Reading'],
      7: ['#DIY', '#Craft', '#Handmade'],
      8: ['#Fitness', '#Workout', '#Gym'],
      9: ['#Food', '#Cooking', '#Recipe'],
      10: ['#Photography', '#Photo', '#Art'],
      11: ['#Art', '#Design', '#Creative'],
      12: ['#Music', '#Song', '#Concert'],
      13: ['#Travel', '#Adventure', '#Explore'],
      14: ['#Tech', '#Technology', '#Innovation'],
      15: ['#Gaming', '#Game', '#Esports'],
      16: ['#Movie', '#Film', '#Cinema'],
      17: ['#Fashion', '#Style', '#Trend'],
      18: ['#Nature', '#Outdoor', '#Wildlife'],
      19: ['#Cooking', '#Recipe', '#Food'],
      20: ['#Study', '#Education', '#Learning'],
      21: ['#Pet', '#Animal', '#Care'],
      22: ['#Garden', '#Plant', '#Green'],
      23: ['#Yoga', '#Meditation', '#Mindfulness'],
      24: ['#Running', '#Marathon', '#Jogging'],
      25: ['#Cycling', '#Bike', '#Ride'],
      26: ['#Swimming', '#Pool', '#Water'],
      27: ['#Tennis', '#Racket', '#Court'],
      28: ['#Basketball', '#Hoops', '#NBA'],
      29: ['#Soccer', '#Football', '#WorldCup'],
      30: ['#Baseball', '#MLB', '#Diamond'],
      31: ['#Volleyball', '#Beach', '#Net'],
      32: ['#Golf', '#Course', '#Tee'],
      33: ['#Hiking', '#Trail', '#Mountain'],
      34: ['#Camping', '#Tent', '#Outdoor'],
      35: ['#Fishing', '#Angler', '#Catch'],
      36: ['#Surfing', '#Wave', '#Beach'],
      37: ['#Skiing', '#Snow', '#Slope'],
      38: ['#Skateboarding', '#Skate', '#Trick'],
      39: ['#Dancing', '#Dance', '#Move'],
      40: ['#Singing', '#Vocal', '#Music'],
      41: ['#Writing', '#Author', '#Story'],
      42: ['#Poetry', '#Poem', '#Verse'],
      43: ['#Painting', '#Canvas', '#Brush'],
      44: ['#Drawing', '#Sketch', '#Pencil'],
      45: ['#Sculpture', '#Art', '#3D'],
      46: ['#Pottery', '#Clay', '#Ceramic'],
      47: ['#Knitting', '#Yarn', '#Wool'],
      48: ['#Sewing', '#Fabric', '#Thread'],
      49: ['#Quilting', '#Quilt', '#Patchwork'],
      50: ['#Embroidery', '#Thread', '#Needle'],
    };
    final tagList = tagsMap.values.toList();
    return tagsMap[id] ?? tagList[id % tagList.length];
  }

  static List<CommunityListResponse> getDummyCommunities({int? limit}) {
    final now = DateTime.now();
    final count = limit ?? 10;
    return List.generate(count, (index) {
      final id = index + 1;
      return CommunityListResponse(
        id: id,
        name: _getDummyCommunityName(id),
        description: 'This is a description for ${_getDummyCommunityName(id)}. Join us for discussions and sharing!',
        points: (id % 10) * 100,
        gradeLevel: (id % 5) + 1,
        postCount: id * 3 + (id % 10) * 10,
        createdAt: now.subtract(Duration(days: id % 30)),
        tags: _getDummyCommunityTags(id),
      );
    });
  }

  static community.CommunityResponse getDummyCommunityDetail(int id) {
    final now = DateTime.now();
    return community.CommunityResponse(
      id: id,
      owner: community.OwnerInfo(id: id, name: 'Owner $id'),
      name: _getDummyCommunityName(id),
      description: 'Place for ${_getDummyCommunityName(id).toLowerCase()} lovers to connect.',
      points: (id % 10) * 100,
      gradeLevel: (id % 5) + 1,
      createdAt: now.subtract(Duration(days: id % 30)),
      tags: _getDummyCommunityTags(id),
    );
  }

  static List<CommunityPostListResponse> getDummyPosts(int channelId) {
    final now = DateTime.now();
    final postTitles = [
      'Blue Day',
      'I\'ve been living with my parrot',
      'Took a walk with my cutieee parrot today',
      'Parrot behavior question',
      'Best toys for parrots',
    ];
    final authors = [
      {'name': 'Blue Day', 'username': 'sprout'},
      {'name': 'Mia', 'username': 'tree'},
      {'name': 'Alex', 'username': 'birdlover'},
      {'name': 'Sam', 'username': 'parrotfan'},
      {'name': 'Jordan', 'username': 'feathers'},
    ];
    
    return List.generate(5, (index) {
      final id = (channelId * 100) + index + 1;
      final author = authors[index % authors.length];
      return CommunityPostListResponse(
        id: id,
        channelId: channelId,
        channelName: _getDummyCommunityName(channelId),
        title: postTitles[index % postTitles.length],
        body: index == 0 
          ? 'I\'ve been living with my parrot for about a year now, and I\'m still learning something new every day. Lately, I\'ve noticed they\'ve become more vocal in the mornings and seem especially interested in sounds from outside the window. Has anyone else experienced this? I\'d love to hear how you keep your parrots engaged and happy during the day.'
          : 'This is a post about parrots and community discussions.',
        thumbnailUrl: index == 1 ? 'https://picsum.photos/200/200?random=$id' : null,
        author: AuthorInfo(
          id: id,
          name: author['name'] as String,
          profileImageUrl: 'https://picsum.photos/40/40?random=${id + 1000}',
          rating: (index % 5) * 20,
        ),
        reactionCount: ReactionCount(
          likeCount: 27 + (index * 3),
          dislikeCount: index % 2,
        ),
        commentCount: 3 + index,
        createdAt: now.subtract(Duration(minutes: (index + 1) * 10)),
      );
    });
  }

  static CommunityPostResponse getDummyPostDetail(int id) {
    final now = DateTime.now();
    final channelId = (id ~/ 100);
    return CommunityPostResponse(
      id: id,
      channelId: channelId > 0 ? channelId : 1,
      channelName: _getDummyCommunityName(channelId > 0 ? channelId : 1),
      title: 'Blue Day',
      body: 'I\'ve been living with my parrot for about a year now, and I\'m still learning something new every day. Lately, I\'ve noticed they\'ve become more vocal in the mornings and seem especially interested in sounds from outside the window. Has anyone else experienced this? I\'d love to hear how you keep your parrots engaged and happy during the day.',
      imageUrls: [
        'https://picsum.photos/400/300?random=$id',
      ],
      author: AuthorInfo(
        id: id,
        name: 'Blue Day',
        profileImageUrl: 'https://picsum.photos/50/50?random=${id + 1000}',
        rating: 75,
      ),
      reactionCount: ReactionCount(
        likeCount: 27,
        dislikeCount: 0,
      ),
      commentCount: 3,
      createdAt: now.subtract(Duration(minutes: 2)),
    );
  }

  static List<CommunityCommentResponse> getDummyCommentsWithReplies(int postId) {
    final now = DateTime.now();
    return [
      CommunityCommentResponse(
        id: postId * 1000 + 1,
        postId: postId,
        author: AuthorInfo(
          id: 1,
          name: 'Commenter 1',
          profileImageUrl: 'https://picsum.photos/36/36?random=1001',
          rating: 50,
        ),
        parentId: null,
        message: 'Great post! I have similar experiences with my parrot.',
        reactionCount: ReactionCount(likeCount: 5, dislikeCount: 0),
        replies: [
          CommunityCommentResponse(
            id: postId * 1000 + 10,
            postId: postId,
            author: AuthorInfo(
              id: 10,
              name: 'Replier 1',
              profileImageUrl: 'https://picsum.photos/36/36?random=1010',
              rating: 30,
            ),
            parentId: postId * 1000 + 1,
            message: 'Thanks for sharing!',
            reactionCount: ReactionCount(likeCount: 2, dislikeCount: 0),
            replies: [],
            createdAt: now.subtract(Duration(minutes: 1)),
          ),
        ],
        createdAt: now.subtract(Duration(minutes: 5)),
      ),
      CommunityCommentResponse(
        id: postId * 1000 + 2,
        postId: postId,
        author: AuthorInfo(
          id: 2,
          name: 'Commenter 2',
          profileImageUrl: 'https://picsum.photos/36/36?random=1002',
          rating: 75,
        ),
        parentId: null,
        message: 'My parrot loves morning sounds too!',
        reactionCount: ReactionCount(likeCount: 3, dislikeCount: 0),
        replies: [],
        createdAt: now.subtract(Duration(minutes: 10)),
      ),
    ];
  }

  static PageCommunityListResponse getDummyPageCommunityList({required int page, required int limit}) {
    final now = DateTime.now();
    final communities = List.generate(limit, (index) {
      final id = (page - 1) * limit + index + 1;
      return CommunityListResponse(
        id: id,
        name: _getDummyCommunityName(id),
        description: 'This is a description for ${_getDummyCommunityName(id)}. Join us for discussions and sharing!',
        points: (id % 10) * 100,
        gradeLevel: (id % 5) + 1,
        postCount: id * 3,
        createdAt: now.subtract(Duration(days: id % 30)),
        tags: _getDummyCommunityTags(id),
      );
    });

    return PageCommunityListResponse(
      totalPages: 5,
      totalElements: 100,
      size: limit,
      content: communities,
      number: page - 1,
      first: page == 1,
      numberOfElements: communities.length,
      last: page >= 5,
      empty: false,
    );
  }

  static community.CommunityResponse getDummyCommunityResponse(int id) {
    final now = DateTime.now();
    return community.CommunityResponse(
      id: id,
      owner: community.OwnerInfo(id: id, name: 'Owner $id'),
      name: _getDummyCommunityName(id),
      description: 'Place for ${_getDummyCommunityName(id).toLowerCase()} lovers to connect.',
      points: (id % 10) * 100,
      gradeLevel: (id % 5) + 1,
      createdAt: now.subtract(Duration(days: id % 30)),
      tags: _getDummyCommunityTags(id),
    );
  }

  static PageCommunityPostListResponse getDummyPageCommunityPostList({
    required int channelId,
    required int page,
    required int limit,
  }) {
    final now = DateTime.now();
    final posts = List.generate(limit, (index) {
      final id = (page - 1) * limit + index + 1;
      return CommunityPostListResponse(
        id: id,
        channelId: channelId,
        channelName: 'Channel $channelId',
        title: 'Post Title $id',
        body: 'This is the body content for post $id. It contains some interesting information.',
        thumbnailUrl: 'https://picsum.photos/${200 + id}',
        author: AuthorInfo(
          id: id,
          name: 'Author $id',
          profileImageUrl: 'https://picsum.photos/${100 + id}',
          rating: (id % 5) * 20,
        ),
        reactionCount: ReactionCount(
          likeCount: id * 2,
          dislikeCount: id % 3,
        ),
        commentCount: id * 3,
        createdAt: now.subtract(Duration(hours: id % 24)),
      );
    });

    return PageCommunityPostListResponse(
      totalPages: 10,
      totalElements: 200,
      size: limit,
      content: posts,
      number: page - 1,
      first: page == 1,
      numberOfElements: posts.length,
      last: page >= 10,
      empty: false,
    );
  }

  static CommunityPostResponse getDummyCommunityPostResponse(int id) {
    final now = DateTime.now();
    return CommunityPostResponse(
      id: id,
      channelId: (id % 5) + 1,
      channelName: 'Channel ${(id % 5) + 1}',
      title: 'Post Title $id',
      body: 'This is the detailed body content for post $id. It contains comprehensive information about the topic.',
      imageUrls: [
        'https://picsum.photos/${200 + id}',
        'https://picsum.photos/${201 + id}',
        'https://picsum.photos/${202 + id}',
      ],
      author: AuthorInfo(
        id: id,
        name: 'Author $id',
        profileImageUrl: 'https://picsum.photos/${100 + id}',
        rating: (id % 5) * 20,
      ),
      reactionCount: ReactionCount(
        likeCount: id * 2,
        dislikeCount: id % 3,
      ),
      commentCount: id * 3,
      createdAt: now.subtract(Duration(hours: id % 24)),
    );
  }

  static PageCommunityCommentListResponse getDummyPageCommunityCommentList({
    required int postId,
    required int page,
    required int limit,
  }) {
    final now = DateTime.now();
    final comments = List.generate(limit, (index) {
      final id = (page - 1) * limit + index + 1;
      return CommunityCommentListResponse(
        id: id,
        postId: postId,
        author: AuthorInfo(
          id: id,
          name: 'Commenter $id',
          profileImageUrl: 'https://picsum.photos/${100 + id}',
          rating: (id % 5) * 20,
        ),
        parentId: null,
        message: 'This is a comment message $id for post $postId.',
        reactionCount: ReactionCount(
          likeCount: id,
          dislikeCount: id % 2,
        ),
        replyCount: id % 3,
        createdAt: now.subtract(Duration(minutes: id % 60)),
      );
    });

    return PageCommunityCommentListResponse(
      totalPages: 5,
      totalElements: 50,
      size: limit,
      content: comments,
      number: page - 1,
      first: page == 1,
      numberOfElements: comments.length,
      last: page >= 5,
      empty: false,
    );
  }

  static List<CommunityCommentResponse> getDummyCommunityCommentsWithReplies(int postId) {
    final now = DateTime.now();
    return List.generate(5, (index) {
      final id = index + 1;
      return CommunityCommentResponse(
        id: id,
        postId: postId,
        author: AuthorInfo(
          id: id,
          name: 'Commenter $id',
          profileImageUrl: 'https://picsum.photos/${100 + id}',
          rating: (id % 5) * 20,
        ),
        parentId: null,
        message: 'This is a comment message $id for post $postId.',
        reactionCount: ReactionCount(
          likeCount: id,
          dislikeCount: id % 2,
        ),
        replies: List.generate(id % 3, (replyIndex) {
          final replyId = id * 100 + replyIndex + 1;
          return CommunityCommentResponse(
            id: replyId,
            postId: postId,
            author: AuthorInfo(
              id: replyId,
              name: 'Replier $replyId',
              profileImageUrl: 'https://picsum.photos/${100 + replyId}',
              rating: (replyId % 5) * 20,
            ),
            parentId: id,
            message: 'This is a reply $replyIndex to comment $id.',
            reactionCount: ReactionCount(
              likeCount: replyId % 5,
              dislikeCount: 0,
            ),
            replies: [],
            createdAt: now.subtract(Duration(minutes: replyIndex)),
          );
        }),
        createdAt: now.subtract(Duration(minutes: id * 10)),
      );
    });
  }

  static CommunityCommentResponse getDummyCommunityCommentResponse(int id) {
    final now = DateTime.now();
    return CommunityCommentResponse(
      id: id,
      postId: (id % 10) + 1,
      author: AuthorInfo(
        id: id,
        name: 'Commenter $id',
        profileImageUrl: 'https://picsum.photos/${100 + id}',
        rating: (id % 5) * 20,
      ),
      parentId: null,
      message: 'This is a comment message $id.',
      reactionCount: ReactionCount(
        likeCount: id,
        dislikeCount: id % 2,
      ),
      replies: [],
      createdAt: now.subtract(Duration(minutes: id % 60)),
    );
  }

  static final List<Map<String, dynamic>> _chatRoomData = [
    {
      'productTitle': '\$20 Fresh Apple',
      'sellerName': 'Olivia Martin',
      'buyerName': 'Julee',
      'sellerUserType': 'root',
      'buyerUserType': 'tree',
      'lastMessage': 'Nice. Has it been used a lot?',
      'lastMessageTime': DateTime.now().subtract(Duration(minutes: 12)),
      'unreadCount': 3,
    },
    {
      'productTitle': 'Vintage Camera',
      'sellerName': 'Wilbur',
      'buyerName': 'Joy',
      'sellerUserType': 'root',
      'buyerUserType': 'sprout',
      'lastMessage': 'NO WAY...',
      'lastMessageTime': DateTime.now().subtract(Duration(hours: 1)),
      'unreadCount': 1,
    },
    {
      'productTitle': 'Mechanical Keyboard',
      'sellerName': 'Evan',
      'buyerName': 'Rio',
      'sellerUserType': 'sprout',
      'buyerUserType': 'tree',
      'lastMessage': 'I don\'t care.',
      'lastMessageTime': DateTime.now().subtract(Duration(hours: 2)),
      'unreadCount': 0,
    },
    {
      'productTitle': 'Gaming Mouse',
      'sellerName': 'Sarah',
      'buyerName': 'Bella',
      'sellerUserType': 'root',
      'buyerUserType': 'tree',
      'lastMessage': 'How much for a bag?',
      'lastMessageTime': DateTime.now().subtract(Duration(hours: 3)),
      'unreadCount': 0,
    },
    {
      'productTitle': 'Black Hoodie',
      'sellerName': 'Mike',
      'buyerName': 'Sadie',
      'sellerUserType': 'tree',
      'buyerUserType': 'sprout',
      'lastMessage': 'Perfect condition!',
      'lastMessageTime': DateTime.now().subtract(Duration(days: 1)),
      'unreadCount': 0,
    },
  ];

  static dynamic getDummyChatRoom(int productId) {
    final index = (productId - 1) % _chatRoomData.length;
    final data = _chatRoomData[index];
    return {
      'id': productId,
      'productId': productId,
      'productTitle': data['productTitle'] as String,
      'sellerId': 1,
      'sellerName': data['sellerName'] as String,
      'sellerUserType': data['sellerUserType'] as String,
      'buyerId': 2,
      'buyerName': data['buyerName'] as String,
      'buyerUserType': data['buyerUserType'] as String,
      'createdAt': DateTime.now().toIso8601String(),
      'lastMessage': data['lastMessage'] as String?,
      'lastMessageTime': (data['lastMessageTime'] as DateTime).toIso8601String(),
      'unreadCount': data['unreadCount'] as int,
    };
  }

  static List<dynamic> getDummyChatRooms() {
    return List.generate(_chatRoomData.length, (index) => getDummyChatRoom(index + 1));
  }

  static dynamic getDummyChatMessagePage(int chatRoomId) {
    final now = DateTime.now();
    final messages = [
      {
        'id': 1,
        'chatRoomId': chatRoomId,
        'senderId': 2,
        'senderName': 'User',
        'message': 'hiiii',
        'createdAt': now.subtract(Duration(hours: 2, minutes: 21)).toIso8601String(),
      },
      {
        'id': 2,
        'chatRoomId': chatRoomId,
        'senderId': 2,
        'senderName': 'User',
        'message': 'are these locally grown?',
        'createdAt': now.subtract(Duration(hours: 2, minutes: 21)).toIso8601String(),
      },
      {
        'id': 3,
        'chatRoomId': chatRoomId,
        'senderId': 1,
        'senderName': 'Olivia Martin',
        'message': 'Yes, they\'re from a nearby farm and picked this morning.',
        'createdAt': now.subtract(Duration(hours: 2, minutes: 23)).toIso8601String(),
      },
      {
        'id': 4,
        'chatRoomId': chatRoomId,
        'senderId': 2,
        'senderName': 'User',
        'message': 'Nice. Are they sweet or more tart?',
        'createdAt': now.subtract(Duration(hours: 2, minutes: 23)).toIso8601String(),
      },
      {
        'id': 5,
        'chatRoomId': chatRoomId,
        'senderId': 1,
        'senderName': 'Olivia Martin',
        'message': 'They\'re crisp and sweet',
        'createdAt': now.subtract(Duration(hours: 2, minutes: 26)).toIso8601String(),
      },
      {
        'id': 6,
        'chatRoomId': chatRoomId,
        'senderId': 1,
        'senderName': 'Olivia Martin',
        'message': 'great for eating fresh.',
        'createdAt': now.subtract(Duration(hours: 2, minutes: 27)).toIso8601String(),
      },
      {
        'id': 7,
        'chatRoomId': chatRoomId,
        'senderId': 2,
        'senderName': 'User',
        'message': 'Thats Goooood',
        'createdAt': now.subtract(Duration(hours: 2, minutes: 30)).toIso8601String(),
      },
      {
        'id': 8,
        'chatRoomId': chatRoomId,
        'senderId': 2,
        'senderName': 'User',
        'message': 'How muck for a bag?',
        'createdAt': now.subtract(Duration(hours: 2, minutes: 31)).toIso8601String(),
      },
      {
        'id': 9,
        'chatRoomId': chatRoomId,
        'senderId': 1,
        'senderName': 'Olivia Martin',
        'message': 'It\'s \$5 per bag',
        'createdAt': now.subtract(Duration(hours: 2, minutes: 31)).toIso8601String(),
      },
      {
        'id': 10,
        'chatRoomId': chatRoomId,
        'senderId': 2,
        'senderName': 'User',
        'message': 'Nahhhhhhhhhhh Any chance for a discount?',
        'createdAt': now.subtract(Duration(hours: 2, minutes: 32)).toIso8601String(),
      },
    ];

    return {
      'totalPages': 1,
      'totalElements': messages.length,
      'size': 50,
      'content': messages,
      'number': 0,
      'first': true,
      'numberOfElements': messages.length,
      'last': true,
      'empty': false,
    };
  }
}
