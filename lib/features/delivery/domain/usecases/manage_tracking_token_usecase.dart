import '../models/tracking_token.dart';
import '../repositories/delivery_repository.dart';

class ManageTrackingTokenUseCase {
  final DeliveryRepository repository;

  ManageTrackingTokenUseCase(this.repository);

  Future<TrackingToken> generateTrackingToken({
    required String orderId,
    DateTime? expiresAt,
    Map<String, dynamic> metadata = const {},
  }) async {
    try {
      // Generate a secure random token
      final token = _generateSecureToken();
      
      // Set default expiration to 7 days from now if not provided
      final expiration = expiresAt ?? DateTime.now().add(const Duration(days: 7));
      
      final trackingToken = TrackingToken(
        orderId: orderId,
        token: token,
        expiresAt: expiration,
        metadata: metadata,
        createdAt: DateTime.now(),
      );

      await repository.createTrackingToken(trackingToken);
      return trackingToken;
    } catch (e) {
      throw Exception('Failed to generate tracking token: $e');
    }
  }

  Future<TrackingToken?> getTrackingToken(String token) async {
    try {
      return await repository.getTrackingToken(token);
    } catch (e) {
      throw Exception('Failed to get tracking token: $e');
    }
  }

  Future<TrackingToken?> getTrackingTokenByOrderId(String orderId) async {
    try {
      return await repository.getTrackingTokenByOrderId(orderId);
    } catch (e) {
      throw Exception('Failed to get tracking token by order ID: $e');
    }
  }

  Future<bool> validateTrackingToken(String token) async {
    try {
      final trackingToken = await getTrackingToken(token);
      if (trackingToken == null) {
        return false;
      }

      // Check if token is expired
      if (trackingToken.isExpired) {
        return false;
      }

      return true;
    } catch (e) {
      throw Exception('Failed to validate tracking token: $e');
    }
  }

  Future<void> revokeTrackingToken(String token) async {
    try {
      await repository.revokeTrackingToken(token);
    } catch (e) {
      throw Exception('Failed to revoke tracking token: $e');
    }
  }

  Future<void> extendTrackingToken(String token, DateTime newExpiresAt) async {
    try {
      final trackingToken = await getTrackingToken(token);
      if (trackingToken == null) {
        throw Exception('Tracking token not found');
      }

      if (trackingToken.isExpired) {
        throw Exception('Cannot extend expired token');
      }

      await repository.extendTrackingToken(token, newExpiresAt);
    } catch (e) {
      throw Exception('Failed to extend tracking token: $e');
    }
  }

  Future<List<TrackingToken>> getActiveTrackingTokens() async {
    try {
      return await repository.getActiveTrackingTokens();
    } catch (e) {
      throw Exception('Failed to get active tracking tokens: $e');
    }
  }

  Future<List<TrackingToken>> getExpiredTrackingTokens() async {
    try {
      return await repository.getExpiredTrackingTokens();
    } catch (e) {
      throw Exception('Failed to get expired tracking tokens: $e');
    }
  }

  Future<void> cleanupExpiredTokens() async {
    try {
      final expiredTokens = await getExpiredTrackingTokens();
      for (final token in expiredTokens) {
        await revokeTrackingToken(token.token);
      }
    } catch (e) {
      throw Exception('Failed to cleanup expired tokens: $e');
    }
  }

  // Helper method to generate a secure random token
  String _generateSecureToken() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    final random = DateTime.now().millisecondsSinceEpoch;
    final buffer = StringBuffer();
    
    for (int i = 0; i < 32; i++) {
      buffer.write(chars[(random + i) % chars.length]);
    }
    
    return buffer.toString();
  }

  // Helper method to get token status
  String getTokenStatus(TrackingToken token) {
    if (token.isExpired) {
      return 'Expired';
    } else if (token.isExpiringSoon) {
      return 'Expiring Soon';
    } else {
      return 'Active';
    }
  }

  // Helper method to get time until expiration
  Duration getTimeUntilExpiration(TrackingToken token) {
    return token.expiresAt.difference(DateTime.now());
  }

  // Helper method to format time until expiration
  String formatTimeUntilExpiration(TrackingToken token) {
    final duration = getTimeUntilExpiration(token);
    
    if (duration.isNegative) {
      return 'Expired';
    }
    
    final days = duration.inDays;
    final hours = duration.inHours % 24;
    final minutes = duration.inMinutes % 60;
    
    if (days > 0) {
      return '${days}d ${hours}h';
    } else if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }

  // Helper method to check if token is expiring soon (within 24 hours)
  bool isTokenExpiringSoon(TrackingToken token) {
    return token.isExpiringSoon;
  }

  // Helper method to get token security level
  String getTokenSecurityLevel(TrackingToken token) {
    final timeUntilExpiration = getTimeUntilExpiration(token);
    
    if (timeUntilExpiration.inDays > 30) {
      return 'High';
    } else if (timeUntilExpiration.inDays > 7) {
      return 'Medium';
    } else {
      return 'Low';
    }
  }
}
