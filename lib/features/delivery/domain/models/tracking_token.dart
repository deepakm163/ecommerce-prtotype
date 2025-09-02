import 'package:cloud_firestore/cloud_firestore.dart';

class TrackingToken {
  final String orderId;
  final String token;
  final DateTime expiresAt;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  TrackingToken({
    required this.orderId,
    required this.token,
    required this.expiresAt,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TrackingToken.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TrackingToken(
      orderId: data['orderId'] ?? '',
      token: data['token'] ?? '',
      expiresAt: (data['expiresAt'] as Timestamp).toDate(),
      isActive: data['isActive'] ?? true,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'orderId': orderId,
      'token': token,
      'expiresAt': Timestamp.fromDate(expiresAt),
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  TrackingToken copyWith({
    String? orderId,
    String? token,
    DateTime? expiresAt,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TrackingToken(
      orderId: orderId ?? this.orderId,
      token: token ?? this.token,
      expiresAt: expiresAt ?? this.expiresAt,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Helper methods
  bool get isExpired {
    return DateTime.now().isAfter(expiresAt);
  }

  bool get isValid {
    return isActive && !isExpired;
  }

  Duration get timeUntilExpiry {
    final now = DateTime.now();
    if (now.isAfter(expiresAt)) {
      return Duration.zero;
    }
    return expiresAt.difference(now);
  }

  Duration get timeSinceCreation {
    return DateTime.now().difference(createdAt);
  }

  // Generate a secure tracking token
  static String generateToken() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    final random = DateTime.now().millisecondsSinceEpoch;
    final buffer = StringBuffer();
    
    for (int i = 0; i < 16; i++) {
      buffer.write(chars[(random + i) % chars.length]);
    }
    
    return buffer.toString();
  }

  // Create a tracking token with default expiry (24 hours)
  static TrackingToken createForOrder(String orderId, {Duration? expiryDuration}) {
    final now = DateTime.now();
    final expiry = now.add(expiryDuration ?? Duration(hours: 24));
    
    return TrackingToken(
      orderId: orderId,
      token: generateToken(),
      expiresAt: expiry,
      isActive: true,
      createdAt: now,
      updatedAt: now,
    );
  }

  @override
  String toString() {
    return 'TrackingToken(orderId: $orderId, token: $token, expiresAt: $expiresAt, isActive: $isActive)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TrackingToken &&
        other.orderId == orderId &&
        other.token == token;
  }

  @override
  int get hashCode {
    return orderId.hashCode ^ token.hashCode;
  }
}
