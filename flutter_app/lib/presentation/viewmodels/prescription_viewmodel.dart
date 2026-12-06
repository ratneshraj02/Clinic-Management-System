// Prescription ViewModel (MVVM).
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/prescription_model.dart';
import '../../data/repositories/prescription_repository.dart';

@immutable
class PrescriptionState {
  final PrescriptionModel? prescription;
  final bool isLoading;
  final bool isCreating;
  final Object? error;
  final String? message;

  const PrescriptionState({
    this.prescription,
    this.isLoading = false,
    this.isCreating = false,
    this.error,
    this.message,
  });

  PrescriptionState copyWith({
    PrescriptionModel? prescription,
    bool? isLoading,
    bool? isCreating,
    Object? error,
    String? message,
    bool clearError = false,
  }) {
    return PrescriptionState(
      prescription: prescription ?? this.prescription,
      isLoading: isLoading ?? this.isLoading,
      isCreating: isCreating ?? this.isCreating,
      error: clearError ? null : (error ?? this.error),
      message: message,
    );
  }
}

class PrescriptionViewModel extends Notifier<PrescriptionState> {
  PrescriptionRepository get _repo => ref.read(prescriptionRepositoryProvider);

  @override
  PrescriptionState build() => const PrescriptionState();

  /// GET /api/prescriptions/appointment/:id
  Future<void> loadByAppointment(int appointmentId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final prescription = await _repo.getByAppointment(appointmentId);
      state = state.copyWith(prescription: prescription, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e);
    }
  }

  /// POST /api/prescriptions
  Future<bool> create(Map<String, dynamic> body) async {
    state = state.copyWith(isCreating: true, clearError: true);
    try {
      await _repo.create(body);
      state = state.copyWith(isCreating: false, message: 'Prescription created successfully');
      return true;
    } catch (e) {
      state = state.copyWith(isCreating: false, error: e);
      return false;
    }
  }

  void clearMessage() => state = state.copyWith(message: null);
}

final prescriptionViewModelProvider =
    NotifierProvider<PrescriptionViewModel, PrescriptionState>(PrescriptionViewModel.new);
