// Standard envelope returned by the backend (see backend_api/sample.md).
import 'bill_model.dart';

class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;

  ApiResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic) fromJson,
  ) {
    return ApiResponse<T>(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: json['data'] != null ? fromJson(json['data']) : null,
    );
  }

  /// Parse an envelope whose `data` is a JSON array.
  static List<T> listFromJson<T>(
    Map<String, dynamic> json,
    T Function(dynamic) fromJson,
  ) {
    final rawList = json['data'];
    return (rawList as List? ?? const []).map((e) => fromJson(e)).toList();
  }
}

/// Bills GET returns { success, message, data: { bills: [...], summary: {...} } }.
class BillListResponse {
  final List<BillModel> bills;
  final BillSummary summary;

  BillListResponse({required this.bills, required this.summary});

  factory BillListResponse.fromJson(Map<String, dynamic> json) {
    final raw = json['data'] as Map<String, dynamic>?;
    final billsRaw = raw?['bills'] as List? ?? const [];
    final summaryRaw = raw?['summary'] as Map<String, dynamic>? ?? const {};
    return BillListResponse(
      bills: billsRaw.map((e) => BillModel.fromJson(e)).toList(),
      summary: BillSummary.fromJson(summaryRaw),
    );
  }
}

class BillSummary {
  final String totalRevenue;
  final String paidRevenue;
  final String pendingRevenue;
  final int totalCount;

  BillSummary({
    required this.totalRevenue,
    required this.paidRevenue,
    required this.pendingRevenue,
    required this.totalCount,
  });

  factory BillSummary.fromJson(Map<String, dynamic> json) {
    return BillSummary(
      totalRevenue: json['totalRevenue'] as String? ?? '0.00',
      paidRevenue: json['paidRevenue'] as String? ?? '0.00',
      pendingRevenue: json['pendingRevenue'] as String? ?? '0.00',
      totalCount: (json['totalCount'] as num?)?.toInt() ?? 0,
    );
  }
}
