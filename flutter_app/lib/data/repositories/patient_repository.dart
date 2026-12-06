// Patient repository.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/api_response.dart';
import '../models/patient_model.dart';
import 'base_repository.dart';

final patientRepositoryProvider = Provider((ref) => PatientRepository());

class PatientRepository extends BaseRepository {
  PatientRepository();

  /// GET /api/patients?search=
  Future<List<PatientModel>> getPatients({String? search}) async {
    return guard(() async {
      final response = await dio.get('/patients', queryParameters: {
        if (search != null && search.isNotEmpty) 'search': search,
      });
      return ApiResponse.listFromJson<PatientModel>(
        response.data as Map<String, dynamic>,
        (e) => PatientModel.fromJson(e as Map<String, dynamic>),
      );
    });
  }

  /// POST /api/patients
  Future<PatientModel> registerPatient(Map<String, dynamic> body) async {
    return guard(() async {
      final response = await dio.post('/patients', data: body);
      return ApiResponse<PatientModel>.fromJson(
        response.data as Map<String, dynamic>,
        (e) => PatientModel.fromJson(e as Map<String, dynamic>),
      ).data!;
    });
  }
}
