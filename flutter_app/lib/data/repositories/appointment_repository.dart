// Appointment repository.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/api_response.dart';
import '../models/appointment_model.dart';
import 'base_repository.dart';

final appointmentRepositoryProvider = Provider((ref) => AppointmentRepository());

class AppointmentRepository extends BaseRepository {
  AppointmentRepository();

  /// POST /api/appointments
  Future<AppointmentModel> bookAppointment(Map<String, dynamic> body) async {
    return guard(() async {
      final response = await dio.post('/appointments', data: body);
      return ApiResponse<AppointmentModel>.fromJson(
        response.data as Map<String, dynamic>,
        (e) => AppointmentModel.fromJson(e as Map<String, dynamic>),
      ).data!;
    });
  }

  /// GET /api/appointments?doctor_id=&date=
  Future<List<AppointmentModel>> getQueue(int doctorId, String date) async {
    return guard(() async {
      final response = await dio.get('/appointments', queryParameters: {
        'doctor_id': doctorId,
        'date': date,
      });
      return ApiResponse.listFromJson<AppointmentModel>(
        response.data as Map<String, dynamic>,
        (e) => AppointmentModel.fromJson(e as Map<String, dynamic>),
      );
    });
  }

  /// PATCH /api/appointments/{id}/status
  Future<AppointmentModel> updateStatus(int id, String status) async {
    return guard(() async {
      final response = await dio.patch(
        '/appointments/$id/status',
        data: {'status': status},
      );
      return ApiResponse<AppointmentModel>.fromJson(
        response.data as Map<String, dynamic>,
        (e) => AppointmentModel.fromJson(e as Map<String, dynamic>),
      ).data!;
    });
  }
}
