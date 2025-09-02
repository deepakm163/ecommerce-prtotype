import '../models/shipment.dart';
import '../models/driver_location.dart';
import '../models/tracking_token.dart';
import '../repositories/delivery_repository.dart';

class DeliveryAnalyticsUseCase {
  final DeliveryRepository repository;

  DeliveryAnalyticsUseCase(this.repository);

  Future<Map<String, dynamic>> getDeliveryMetrics({
    DateTime? startDate,
    DateTime? endDate,
    String? driverId,
  }) async {
    try {
      final shipments = await repository.getShipmentsByDateRange(
        startDate: startDate,
        endDate: endDate,
        driverId: driverId,
      );

      final totalShipments = shipments.length;
      final deliveredShipments = shipments.where((s) => s.status == ShipmentStatus.delivered).length;
      final failedShipments = shipments.where((s) => s.status == ShipmentStatus.failed).length;
      final cancelledShipments = shipments.where((s) => s.status == ShipmentStatus.cancelled).length;
      final inTransitShipments = shipments.where((s) => s.status == ShipmentStatus.inTransit).length;
      final pendingShipments = shipments.where((s) => s.status == ShipmentStatus.pending).length;

      final successRate = totalShipments > 0 ? (deliveredShipments / totalShipments) * 100 : 0;
      final failureRate = totalShipments > 0 ? (failedShipments / totalShipments) * 100 : 0;
      final cancellationRate = totalShipments > 0 ? (cancelledShipments / totalShipments) * 100 : 0;

      // Calculate average delivery time
      double averageDeliveryTime = 0;
      if (deliveredShipments > 0) {
        final deliveredTimes = shipments
            .where((s) => s.status == ShipmentStatus.delivered && s.deliveredAt != null)
            .map((s) => s.deliveredAt!.difference(s.createdAt).inMinutes)
            .toList();
        
        if (deliveredTimes.isNotEmpty) {
          averageDeliveryTime = deliveredTimes.reduce((a, b) => a + b) / deliveredTimes.length;
        }
      }

      return {
        'totalShipments': totalShipments,
        'deliveredShipments': deliveredShipments,
        'failedShipments': failedShipments,
        'cancelledShipments': cancelledShipments,
        'inTransitShipments': inTransitShipments,
        'pendingShipments': pendingShipments,
        'successRate': successRate,
        'failureRate': failureRate,
        'cancellationRate': cancellationRate,
        'averageDeliveryTimeMinutes': averageDeliveryTime,
        'averageDeliveryTimeHours': averageDeliveryTime / 60,
      };
    } catch (e) {
      throw Exception('Failed to get delivery metrics: $e');
    }
  }

  Future<Map<String, dynamic>> getDriverPerformance({
    required String driverId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final shipments = await repository.getShipmentsByDriver(driverId);
      
      // Filter by date range if provided
      final filteredShipments = startDate != null && endDate != null
          ? shipments.where((s) => s.createdAt.isAfter(startDate) && s.createdAt.isBefore(endDate)).toList()
          : shipments;

      final totalShipments = filteredShipments.length;
      final deliveredShipments = filteredShipments.where((s) => s.status == ShipmentStatus.delivered).length;
      final failedShipments = filteredShipments.where((s) => s.status == ShipmentStatus.failed).length;

      final successRate = totalShipments > 0 ? (deliveredShipments / totalShipments) * 100 : 0;
      final failureRate = totalShipments > 0 ? (failedShipments / totalShipments) * 100 : 0;

      // Calculate average delivery time
      double averageDeliveryTime = 0;
      if (deliveredShipments > 0) {
        final deliveredTimes = filteredShipments
            .where((s) => s.status == ShipmentStatus.delivered && s.deliveredAt != null)
            .map((s) => s.deliveredAt!.difference(s.createdAt).inMinutes)
            .toList();
        
        if (deliveredTimes.isNotEmpty) {
          averageDeliveryTime = deliveredTimes.reduce((a, b) => a + b) / deliveredTimes.length;
        }
      }

      // Get driver location data for distance calculation
      final locationHistory = await repository.getDriverLocationHistory(
        driverId: driverId,
        startTime: startDate,
        endTime: endDate,
        limit: 1000,
      );

      double totalDistance = 0;
      if (locationHistory.length > 1) {
        for (int i = 1; i < locationHistory.length; i++) {
          final prev = locationHistory[i - 1];
          final curr = locationHistory[i];
          totalDistance += _calculateDistance(prev.lat, prev.lng, curr.lat, curr.lng);
        }
      }

      return {
        'driverId': driverId,
        'totalShipments': totalShipments,
        'deliveredShipments': deliveredShipments,
        'failedShipments': failedShipments,
        'successRate': successRate,
        'failureRate': failureRate,
        'averageDeliveryTimeMinutes': averageDeliveryTime,
        'averageDeliveryTimeHours': averageDeliveryTime / 60,
        'totalDistanceKm': totalDistance,
        'averageDistancePerShipment': totalShipments > 0 ? totalDistance / totalShipments : 0,
      };
    } catch (e) {
      throw Exception('Failed to get driver performance: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getTopPerformingDrivers({
    DateTime? startDate,
    DateTime? endDate,
    int limit = 10,
  }) async {
    try {
      final shipments = await repository.getShipmentsByDateRange(
        startDate: startDate,
        endDate: endDate,
      );

      // Group shipments by driver
      final driverStats = <String, Map<String, dynamic>>{};
      
      for (final shipment in shipments) {
        if (shipment.driverId == null) continue;
        
        final driverId = shipment.driverId!;
        if (!driverStats.containsKey(driverId)) {
          driverStats[driverId] = {
            'driverId': driverId,
            'totalShipments': 0,
            'deliveredShipments': 0,
            'failedShipments': 0,
            'successRate': 0.0,
            'totalDeliveryTime': 0,
            'deliveryCount': 0,
          };
        }
        
        final stats = driverStats[driverId]!;
        stats['totalShipments'] = (stats['totalShipments'] as int) + 1;
        
        if (shipment.status == ShipmentStatus.delivered) {
          stats['deliveredShipments'] = (stats['deliveredShipments'] as int) + 1;
          if (shipment.deliveredAt != null) {
            final deliveryTime = shipment.deliveredAt!.difference(shipment.createdAt).inMinutes;
            stats['totalDeliveryTime'] = (stats['totalDeliveryTime'] as int) + deliveryTime;
            stats['deliveryCount'] = (stats['deliveryCount'] as int) + 1;
          }
        } else if (shipment.status == ShipmentStatus.failed) {
          stats['failedShipments'] = (stats['failedShipments'] as int) + 1;
        }
      }

      // Calculate success rates and average delivery times
      for (final stats in driverStats.values) {
        final total = stats['totalShipments'] as int;
        final delivered = stats['deliveredShipments'] as int;
        final deliveryCount = stats['deliveryCount'] as int;
        
        stats['successRate'] = total > 0 ? (delivered / total) * 100 : 0;
        stats['averageDeliveryTimeMinutes'] = deliveryCount > 0 ? (stats['totalDeliveryTime'] as int) / deliveryCount : 0;
        stats['averageDeliveryTimeHours'] = stats['averageDeliveryTimeMinutes'] / 60;
      }

      // Sort by success rate and return top performers
      final sortedDrivers = driverStats.values.toList()
        ..sort((a, b) => (b['successRate'] as double).compareTo(a['successRate'] as double));

      return sortedDrivers.take(limit).toList();
    } catch (e) {
      throw Exception('Failed to get top performing drivers: $e');
    }
  }

  Future<Map<String, dynamic>> getDeliveryTrends({
    DateTime? startDate,
    DateTime? endDate,
    String period = 'day', // day, week, month
  }) async {
    try {
      final shipments = await repository.getShipmentsByDateRange(
        startDate: startDate,
        endDate: endDate,
      );

      final trends = <String, Map<String, dynamic>>{};
      
      for (final shipment in shipments) {
        String periodKey;
        switch (period) {
          case 'day':
            periodKey = '${shipment.createdAt.year}-${shipment.createdAt.month.toString().padLeft(2, '0')}-${shipment.createdAt.day.toString().padLeft(2, '0')}';
            break;
          case 'week':
            final weekStart = shipment.createdAt.subtract(Duration(days: shipment.createdAt.weekday - 1));
            periodKey = '${weekStart.year}-W${weekStart.day ~/ 7 + 1}';
            break;
          case 'month':
            periodKey = '${shipment.createdAt.year}-${shipment.createdAt.month.toString().padLeft(2, '0')}';
            break;
          default:
            periodKey = '${shipment.createdAt.year}-${shipment.createdAt.month.toString().padLeft(2, '0')}-${shipment.createdAt.day.toString().padLeft(2, '0')}';
        }
        
        if (!trends.containsKey(periodKey)) {
          trends[periodKey] = {
            'period': periodKey,
            'totalShipments': 0,
            'deliveredShipments': 0,
            'failedShipments': 0,
            'successRate': 0.0,
          };
        }
        
        final trend = trends[periodKey]!;
        trend['totalShipments'] = (trend['totalShipments'] as int) + 1;
        
        if (shipment.status == ShipmentStatus.delivered) {
          trend['deliveredShipments'] = (trend['deliveredShipments'] as int) + 1;
        } else if (shipment.status == ShipmentStatus.failed) {
          trend['failedShipments'] = (trend['failedShipments'] as int) + 1;
        }
      }

      // Calculate success rates
      for (final trend in trends.values) {
        final total = trend['totalShipments'] as int;
        final delivered = trend['deliveredShipments'] as int;
        trend['successRate'] = total > 0 ? (delivered / total) * 100 : 0;
      }

      return {
        'period': period,
        'trends': trends.values.toList()
          ..sort((a, b) => (a['period'] as String).compareTo(b['period'] as String)),
      };
    } catch (e) {
      throw Exception('Failed to get delivery trends: $e');
    }
  }

  Future<Map<String, dynamic>> getTrackingTokenAnalytics({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final activeTokens = await repository.getActiveTrackingTokens();
      final expiredTokens = await repository.getExpiredTrackingTokens();
      
      // Filter by date range if provided
      final filteredActiveTokens = startDate != null && endDate != null
          ? activeTokens.where((t) => t.createdAt.isAfter(startDate) && t.createdAt.isBefore(endDate)).toList()
          : activeTokens;
      
      final filteredExpiredTokens = startDate != null && endDate != null
          ? expiredTokens.where((t) => t.createdAt.isAfter(startDate) && t.createdAt.isBefore(endDate)).toList()
          : expiredTokens;

      final totalTokens = filteredActiveTokens.length + filteredExpiredTokens.length;
      final activeTokensCount = filteredActiveTokens.length;
      final expiredTokensCount = filteredExpiredTokens.length;
      final expiringSoonCount = filteredActiveTokens.where((t) => t.isExpiringSoon).length;

      return {
        'totalTokens': totalTokens,
        'activeTokens': activeTokensCount,
        'expiredTokens': expiredTokensCount,
        'expiringSoonTokens': expiringSoonCount,
        'activeRate': totalTokens > 0 ? (activeTokensCount / totalTokens) * 100 : 0,
        'expiredRate': totalTokens > 0 ? (expiredTokensCount / totalTokens) * 100 : 0,
      };
    } catch (e) {
      throw Exception('Failed to get tracking token analytics: $e');
    }
  }

  // Helper method to calculate distance between two points
  double _calculateDistance(double lat1, double lng1, double lat2, double lng2) {
    const double earthRadius = 6371; // Earth's radius in kilometers
    
    final double dLat = _degreesToRadians(lat2 - lat1);
    final double dLng = _degreesToRadians(lng2 - lng1);
    
    final double a = (dLat / 2).sin() * (dLat / 2).sin() +
        (lat1 * _degreesToRadians(lat1)).cos() *
        (lat2 * _degreesToRadians(lat2)).cos() *
        (dLng / 2).sin() * (dLng / 2).sin();
    
    final double c = 2 * (a.sqrt()).asin();
    
    return earthRadius * c;
  }

  // Helper method to convert degrees to radians
  double _degreesToRadians(double degrees) {
    return degrees * (3.14159265359 / 180);
  }
}
