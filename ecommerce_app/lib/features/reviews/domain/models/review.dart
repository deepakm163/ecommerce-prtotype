import 'package:cloud_firestore/cloud_firestore.dart';

enum ReviewStatus { pending, approved, rejected }

class Review {
  final String id;
  final String productId;
  final String userId;
  final int rating; // 1..5
  final String? title;
  final String? body;
  final List<String> photos;
  final ReviewStatus status;
  final DateTime createdAt;

  Review({
    required this.id,
    required this.productId,
    required this.userId,
    required this.rating,
    this.title,
    this.body,
    this.photos = const [],
    this.status = ReviewStatus.pending,
    required this.createdAt,
  });

  factory Review.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Review(
      id: doc.id,
      productId: data['productId'] ?? '',
      userId: data['userId'] ?? '',
      rating: (data['rating'] ?? 0) as int,
      title: data['title'] as String?,
      body: data['body'] as String?,
      photos: List<String>.from(data['photos'] ?? const []),
      status: _parseStatus(data['status'] as String?),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'productId': productId,
      'userId': userId,
      'rating': rating,
      'title': title,
      'body': body,
      'photos': photos,
      'status': status.name,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  static ReviewStatus _parseStatus(String? value) {
    switch (value) {
      case 'approved':
        return ReviewStatus.approved;
      case 'rejected':
        return ReviewStatus.rejected;
      case 'pending':
      default:
        return ReviewStatus.pending;
    }
  }

  Review copyWith({
    String? id,
    String? productId,
    String? userId,
    int? rating,
    String? title,
    String? body,
    List<String>? photos,
    ReviewStatus? status,
    DateTime? createdAt,
  }) {
    return Review(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      userId: userId ?? this.userId,
      rating: rating ?? this.rating,
      title: title ?? this.title,
      body: body ?? this.body,
      photos: photos ?? this.photos,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
