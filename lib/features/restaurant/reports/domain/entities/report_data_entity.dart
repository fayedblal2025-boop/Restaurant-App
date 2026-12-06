import 'package:equatable/equatable.dart';

class TopSellingItem extends Equatable {
  final String itemName;
  final int orderCount;
  final double totalRevenue;
  final double percentage;

  const TopSellingItem({
    required this.itemName,
    required this.orderCount,
    required this.totalRevenue,
    required this.percentage,
  });

  @override
  List<Object?> get props => [itemName, orderCount, totalRevenue, percentage];
}

class PeakHourStat extends Equatable {
  final String hourLabel;
  final int ordersCount;
  final double loadFactor; // 0.0 to 1.0

  const PeakHourStat({
    required this.hourLabel,
    required this.ordersCount,
    required this.loadFactor,
  });

  @override
  List<Object?> get props => [hourLabel, ordersCount, loadFactor];
}

class RestaurantReportDataEntity extends Equatable {
  final double todaySales;
  final double weekSales;
  final double monthSales;
  final double allTimeSales;
  final int totalOrders;
  final double averageOrderValue;
  final List<TopSellingItem> topSellingItems;
  final List<PeakHourStat> peakHours;

  const RestaurantReportDataEntity({
    required this.todaySales,
    required this.weekSales,
    required this.monthSales,
    this.allTimeSales = 0.0,
    required this.totalOrders,
    required this.averageOrderValue,
    required this.topSellingItems,
    required this.peakHours,
  });

  @override
  List<Object?> get props => [
        todaySales,
        weekSales,
        monthSales,
        allTimeSales,
        totalOrders,
        averageOrderValue,
        topSellingItems,
        peakHours,
      ];
}
