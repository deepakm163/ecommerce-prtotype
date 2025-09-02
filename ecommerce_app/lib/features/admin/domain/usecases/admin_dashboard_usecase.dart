import '../repositories/admin_repository.dart';
import '../models/admin_dashboard_stats.dart';

class AdminDashboardUseCase {
  final AdminRepository _repository;

  AdminDashboardUseCase(this._repository);

  Future<AdminDashboardStats> getDashboardStats(String tenantId, DateTime startDate, DateTime endDate) async {
    return await _repository.getDashboardStats(tenantId, startDate, endDate);
  }

  Future<Map<String, dynamic>> getRevenueStats(String tenantId, DateTime startDate, DateTime endDate) async {
    return await _repository.getRevenueStats(tenantId, startDate, endDate);
  }

  Future<Map<String, dynamic>> getOrderStats(String tenantId, DateTime startDate, DateTime endDate) async {
    return await _repository.getOrderStats(tenantId, startDate, endDate);
  }

  Future<Map<String, dynamic>> getProductStats(String tenantId, DateTime startDate, DateTime endDate) async {
    return await _repository.getProductStats(tenantId, startDate, endDate);
  }

  Future<Map<String, dynamic>> getCustomerStats(String tenantId, DateTime startDate, DateTime endDate) async {
    return await _repository.getCustomerStats(tenantId, startDate, endDate);
  }

  Future<Map<String, dynamic>> generateSalesReport(String tenantId, DateTime startDate, DateTime endDate) async {
    return await _repository.generateSalesReport(tenantId, startDate, endDate);
  }

  Future<Map<String, dynamic>> generateInventoryReport(String tenantId) async {
    return await _repository.generateInventoryReport(tenantId);
  }

  Future<Map<String, dynamic>> generateCustomerReport(String tenantId, DateTime startDate, DateTime endDate) async {
    return await _repository.generateCustomerReport(tenantId, startDate, endDate);
  }

  Future<Map<String, dynamic>> exportData(String tenantId, String dataType, DateTime startDate, DateTime endDate) async {
    return await _repository.exportData(tenantId, dataType, startDate, endDate);
  }

  // Helper methods for common dashboard calculations
  double calculateGrowthRate(double current, double previous) {
    if (previous == 0) return current > 0 ? 100.0 : 0.0;
    return ((current - previous) / previous) * 100;
  }

  String formatCurrency(double amount) {
    return '\$${amount.toStringAsFixed(2)}';
  }

  String formatPercentage(double percentage) {
    return '${percentage.toStringAsFixed(1)}%';
  }

  String formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }

  DateTime getStartOfMonth(DateTime date) {
    return DateTime(date.year, date.month, 1);
  }

  DateTime getEndOfMonth(DateTime date) {
    return DateTime(date.year, date.month + 1, 0);
  }

  DateTime getStartOfWeek(DateTime date) {
    return date.subtract(Duration(days: date.weekday - 1));
  }

  DateTime getEndOfWeek(DateTime date) {
    return date.add(Duration(days: 7 - date.weekday));
  }
}
