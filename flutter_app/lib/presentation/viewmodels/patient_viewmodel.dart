// Patient ViewModel (MVVM).
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/patient_model.dart';
import '../../data/repositories/patient_repository.dart';

/// Patients list state.
@immutable
class PatientsState {
  final List<PatientModel> patients;
  final bool isLoading;
  final bool isRegistering;
  final Object? error;
  final String? message;

  const PatientsState({
    this.patients = const [],
    this.isLoading = false,
    this.isRegistering = false,
    this.error,
    this.message,
  });

  PatientsState copyWith({
    List<PatientModel>? patients,
    bool? isLoading,
    bool? isRegistering,
    Object? error,
    String? message,
    bool clearError = false,
  }) {
    return PatientsState(
      patients: patients ?? this.patients,
      isLoading: isLoading ?? this.isLoading,
      isRegistering: isRegistering ?? this.isRegistering,
      error: clearError ? null : (error ?? this.error),
      message: message,
    );
  }
}

class PatientViewModel extends Notifier<PatientsState> {
  PatientRepository get _repo => ref.read(patientRepositoryProvider);

  @override
  PatientsState build() => const PatientsState();

  /// GET /api/patients?search=
  Future<void> load({String? search}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final patients = await _repo.getPatients(search: search);
      state = state.copyWith(patients: patients, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e);
    }
  }

  /// POST /api/patients
  Future<PatientModel?> register(Map<String, dynamic> body) async {
    state = state.copyWith(isRegistering: true, clearError: true);
    try {
      final patient = await _repo.registerPatient(body);
      state = state.copyWith(
        isRegistering: false,
        patients: [...state.patients, patient],
        message: 'Patient registered successfully',
      );
      return patient;
    } catch (e) {
      state = state.copyWith(isRegistering: false, error: e);
      return null;
    }
  }

  void clearMessage() => state = state.copyWith(message: null);
}

final patientViewModelProvider =
    NotifierProvider<PatientViewModel, PatientsState>(PatientViewModel.new);
