// Prescription repository.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/api_response.dart';
import '../models/prescription_model.dart';
import 'base_repository.dart';

final prescriptionRepositoryProvider = Provider((ref) => PrescriptionRepository());

class PrescriptionRepository extends BaseRepository {
  PrescriptionRepository();

  /// POST /api/prescriptions
  Future<CreatePrescriptionResponse> create(Map<String, dynamic> body) async {
    return guard(() async {
      final response = await dio.post('/prescriptions', data: body);
      return ApiResponse<CreatePrescriptionResponse>.fromJson(
        response.data as Map<String, dynamic>,
        (e) => CreatePrescriptionResponse.fromJson(e as Map<String, dynamic>),
      ).data!;
    });
  }

  /// GET /api/prescriptions/appointment/:appointmentId
  Future<PrescriptionModel> getByAppointment(int appointmentId) async {
    return guard(() async {
      final response = await dio.get('/prescriptions/appointment/$appointmentId');
      return ApiResponse<PrescriptionModel>.fromJson(
        response.data as Map<String, dynamic>,
        (e) => PrescriptionModel.fromJson(e as Map<String, dynamic>),
      ).data!;
    });
  }
}
