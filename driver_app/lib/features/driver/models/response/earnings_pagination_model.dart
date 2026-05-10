import 'package:equatable/equatable.dart';

class EarningsRecordModel extends Equatable {
  final String bookingId;
  final double amount;
  final String date;
  final double tripDistance;
  final String status;

  const EarningsRecordModel({
    required this.bookingId,
    required this.amount,
    required this.date,
    required this.tripDistance,
    required this.status,
  });

  factory EarningsRecordModel.fromJson(Map<String, dynamic> json) {
    return EarningsRecordModel(
      bookingId: json['bookingId'] ?? '',
      amount: (json['amount'] ?? 0.0).toDouble(),
      date: json['date'] ?? '',
      tripDistance: (json['tripDistance'] ?? 0.0).toDouble(),
      status: json['status'] ?? '',
    );
  }

  @override
  List<Object?> get props => [bookingId, amount, date, tripDistance, status];
}

class EarningsPaginationModel extends Equatable {
  final double totalEarnings;
  final int page;
  final int limit;
  final List<EarningsRecordModel> records;

  const EarningsPaginationModel({
    required this.totalEarnings,
    required this.page,
    required this.limit,
    required this.records,
  });

  factory EarningsPaginationModel.fromJson(Map<String, dynamic> json) {
    var list = json['records'] as List? ?? [];
    List<EarningsRecordModel> recordsList =
        list.map((i) => EarningsRecordModel.fromJson(i)).toList();

    return EarningsPaginationModel(
      totalEarnings: (json['totalEarnings'] ?? 0.0).toDouble(),
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 20,
      records: recordsList,
    );
  }

  @override
  List<Object?> get props => [totalEarnings, page, limit, records];
}
