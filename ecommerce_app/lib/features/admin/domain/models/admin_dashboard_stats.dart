class AdminDashboardStats {
  final int totalProducts;
  final int activeProducts;
  final int totalOrders;
  final int pendingOrders;
  final int completedOrders;
  final int totalShipments;
  final int inTransitShipments;
  final int deliveredShipments;
  final double totalRevenue;
  final double monthlyRevenue;
  final int totalCustomers;
  final int newCustomersThisMonth;
  final Map<String, int> ordersByStatus;
  final Map<String, double> revenueByMonth;
  final List<Map<String, dynamic>> topProducts;
  final List<Map<String, dynamic>> recentOrders;

  AdminDashboardStats({
    required this.totalProducts,
    required this.activeProducts,
    required this.totalOrders,
    required this.pendingOrders,
    required this.completedOrders,
    required this.totalShipments,
    required this.inTransitShipments,
    required this.deliveredShipments,
    required this.totalRevenue,
    required this.monthlyRevenue,
    required this.totalCustomers,
    required this.newCustomersThisMonth,
    required this.ordersByStatus,
    required this.revenueByMonth,
    required this.topProducts,
    required this.recentOrders,
  });

  factory AdminDashboardStats.empty() {
    return AdminDashboardStats(
      totalProducts: 0,
      activeProducts: 0,
      totalOrders: 0,
      pendingOrders: 0,
      completedOrders: 0,
      totalShipments: 0,
      inTransitShipments: 0,
      deliveredShipments: 0,
      totalRevenue: 0.0,
      monthlyRevenue: 0.0,
      totalCustomers: 0,
      newCustomersThisMonth: 0,
      ordersByStatus: {},
      revenueByMonth: {},
      topProducts: [],
      recentOrders: [],
    );
  }

  factory AdminDashboardStats.fromMap(Map<String, dynamic> map) {
    return AdminDashboardStats(
      totalProducts: map['totalProducts'] ?? 0,
      activeProducts: map['activeProducts'] ?? 0,
      totalOrders: map['totalOrders'] ?? 0,
      pendingOrders: map['pendingOrders'] ?? 0,
      completedOrders: map['completedOrders'] ?? 0,
      totalShipments: map['totalShipments'] ?? 0,
      inTransitShipments: map['inTransitShipments'] ?? 0,
      deliveredShipments: map['deliveredShipments'] ?? 0,
      totalRevenue: (map['totalRevenue'] ?? 0.0).toDouble(),
      monthlyRevenue: (map['monthlyRevenue'] ?? 0.0).toDouble(),
      totalCustomers: map['totalCustomers'] ?? 0,
      newCustomersThisMonth: map['newCustomersThisMonth'] ?? 0,
      ordersByStatus: Map<String, int>.from(map['ordersByStatus'] ?? {}),
      revenueByMonth: Map<String, double>.from(map['revenueByMonth'] ?? {}),
      topProducts: List<Map<String, dynamic>>.from(map['topProducts'] ?? []),
      recentOrders: List<Map<String, dynamic>>.from(map['recentOrders'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'totalProducts': totalProducts,
      'activeProducts': activeProducts,
      'totalOrders': totalOrders,
      'pendingOrders': pendingOrders,
      'completedOrders': completedOrders,
      'totalShipments': totalShipments,
      'inTransitShipments': inTransitShipments,
      'deliveredShipments': deliveredShipments,
      'totalRevenue': totalRevenue,
      'monthlyRevenue': monthlyRevenue,
      'totalCustomers': totalCustomers,
      'newCustomersThisMonth': newCustomersThisMonth,
      'ordersByStatus': ordersByStatus,
      'revenueByMonth': revenueByMonth,
      'topProducts': topProducts,
      'recentOrders': recentOrders,
    };
  }

  AdminDashboardStats copyWith({
    int? totalProducts,
    int? activeProducts,
    int? totalOrders,
    int? pendingOrders,
    int? completedOrders,
    int? totalShipments,
    int? inTransitShipments,
    int? deliveredShipments,
    double? totalRevenue,
    double? monthlyRevenue,
    int? totalCustomers,
    int? newCustomersThisMonth,
    Map<String, int>? ordersByStatus,
    Map<String, double>? revenueByMonth,
    List<Map<String, dynamic>>? topProducts,
    List<Map<String, dynamic>>? recentOrders,
  }) {
    return AdminDashboardStats(
      totalProducts: totalProducts ?? this.totalProducts,
      activeProducts: activeProducts ?? this.activeProducts,
      totalOrders: totalOrders ?? this.totalOrders,
      pendingOrders: pendingOrders ?? this.pendingOrders,
      completedOrders: completedOrders ?? this.completedOrders,
      totalShipments: totalShipments ?? this.totalShipments,
      inTransitShipments: inTransitShipments ?? this.inTransitShipments,
      deliveredShipments: deliveredShipments ?? this.deliveredShipments,
      totalRevenue: totalRevenue ?? this.totalRevenue,
      monthlyRevenue: monthlyRevenue ?? this.monthlyRevenue,
      totalCustomers: totalCustomers ?? this.totalCustomers,
      newCustomersThisMonth: newCustomersThisMonth ?? this.newCustomersThisMonth,
      ordersByStatus: ordersByStatus ?? this.ordersByStatus,
      revenueByMonth: revenueByMonth ?? this.revenueByMonth,
      topProducts: topProducts ?? this.topProducts,
      recentOrders: recentOrders ?? this.recentOrders,
    );
  }

  double get orderCompletionRate {
    if (totalOrders == 0) return 0.0;
    return (completedOrders / totalOrders) * 100;
  }

  double get shipmentDeliveryRate {
    if (totalShipments == 0) return 0.0;
    return (deliveredShipments / totalShipments) * 100;
  }

  double get productActivationRate {
    if (totalProducts == 0) return 0.0;
    return (activeProducts / totalProducts) * 100;
  }

  @override
  String toString() {
    return 'AdminDashboardStats(totalProducts: $totalProducts, totalOrders: $totalOrders, totalRevenue: $totalRevenue)';
  }
}
