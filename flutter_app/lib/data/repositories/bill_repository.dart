// Bill repository.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/api_response.dart';
import '../models/bill_model.dart';
import 'base_repository.dart';

final billRepositoryProvider = Provider((ref) => BillRepository());

class BillRepository extends BaseRepository {
  BillRepository();

  /// POST /api/bills
  Future<BillModel> generate(Map<String, dynamic> body) async {
    return guard(() async {
      final response = await dio.post('/bills', data: body);
      return ApiResponse<BillModel>.fromJson(
        response.data as Map<String, dynamic>,
        (e) => BillModel.fromJson(e as Map<String, dynamic>),
      ).data!;
    });
  }

  /// GET /api/bills?from=&to=
  Future<BillListResponse> list({String? from, String? to}) async {
    return guard(() async {
      final response = await dio.get('/bills', queryParameters: {
        if (from != null && from.isNotEmpty) 'from': from,
        if (to != null && to.isNotEmpty) 'to': to,
      });
      return BillListResponse.fromJson(response.data as Map<String, dynamic>);
    });
  }
}
