class AuctionModel {
  final String id;
  final String title;
  final String? description;
  final double startingBid;
  final String? category;
  final String? condition;
  final double currentBid;
  final String startTime;
  final String endTime;
  final String? imageUrl;
  final String? createdBy;
  final List<BidEntry> bids;
  final String? highestBidder;
  final bool commissionCalculated;
  final DateTime createdAt;

  AuctionModel({
    required this.id,
    required this.title,
    this.description,
    required this.startingBid,
    this.category,
    this.condition,
    this.currentBid = 0,
    required this.startTime,
    required this.endTime,
    this.imageUrl,
    this.createdBy,
    this.bids = const [],
    this.highestBidder,
    this.commissionCalculated = false,
    required this.createdAt,
  });

  factory AuctionModel.fromJson(Map<String, dynamic> json) {
    return AuctionModel(
      id: json['_id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'],
      startingBid: (json['startingBid'] ?? 0).toDouble(),
      category: json['category'],
      condition: json['condition'],
      currentBid: (json['currentBid'] ?? 0).toDouble(),
      startTime: json['startTime'] ?? '',
      endTime: json['endTime'] ?? '',
      imageUrl: json['image']?['url'],
      createdBy: json['createdBy'],
      bids: (json['bids'] as List?)?.map((b) => BidEntry.fromJson(b)).toList() ?? [],
      highestBidder: json['highestBidder'],
      commissionCalculated: json['CommissionCalculated'] ?? false,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
    );
  }

  bool get isActive {
    final now = DateTime.now();
    final start = DateTime.tryParse(startTime);
    final end = DateTime.tryParse(endTime);
    if (start == null || end == null) return false;
    return now.isAfter(start) && now.isBefore(end);
  }

  bool get hasStarted {
    final start = DateTime.tryParse(startTime);
    if (start == null) return false;
    return DateTime.now().isAfter(start);
  }

  bool get hasEnded {
    final end = DateTime.tryParse(endTime);
    if (end == null) return false;
    return DateTime.now().isAfter(end);
  }
}

class BidEntry {
  final String? userId;
  final String? userName;
  final String? profileImage;
  final double amount;

  BidEntry({this.userId, this.userName, this.profileImage, required this.amount});

  factory BidEntry.fromJson(Map<String, dynamic> json) {
    return BidEntry(
      userId: json['userId'],
      userName: json['userName'],
      profileImage: json['profileImage'],
      amount: (json['amount'] ?? 0).toDouble(),
    );
  }
}
