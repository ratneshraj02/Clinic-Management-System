// Appointment ViewModel (MVVM).
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/appointment_model.dart';
import '../../data/repositories/appointment_repository.dart';

@immutable
class AppointmentState {
  final List<AppointmentModel> queue;
  final bool isLoading;
  final bool isBooking;
  final bool isUpdating;
  final Object? error;
  final String? message;

  const AppointmentState({
    this.queue = const [],
    this.isLoading = false,
    this.isBooking = false,
    this.isUpdating = false,
    this.error,
    this.message,
  });

  AppointmentState copyWith({
    List<AppointmentModel>? queue,
    bool? isLoading,
    bool? isBooking,
    bool? isUpdating,
    Object? error,
    String? message,
    bool clearError = false,
  }) {
    return AppointmentState(
      queue: queue ?? this.queue,
      isLoading: isLoading ?? this.isLoading,
      isBooking: isBooking ?? this.isBooking,
      isUpdating: isUpdating ?? this.isUpdating,
      error: clearError ? null : (error ?? this.error),
      message: message,
    );
  }
}

class AppointmentViewModel extends Notifier<AppointmentState> {
  AppointmentRepository get _repo => ref.read(appointmentRepositoryProvider);

  @override
  AppointmentState build() => const AppointmentState();

  /// GET /api/appointments?doctor_id=&date=
  Future<void> loadQueue(int doctorId, String date) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final queue = await _repo.getQueue(doctorId, date);
      state = state.copyWith(queue: queue, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e);
    }
  }

  /// POST /api/appointments
  Future<AppointmentModel?> book(Map<String, dynamic> body) async {
    state = state.copyWith(isBooking: true, clearError: true);
    try {
      final appt = await _repo.bookAppointment(body);
      state = state.copyWith(
        isBooking: false,
        message: 'Appointment booked successfully',
      );
      return appt;
    } catch (e) {
      state = state.copyWith(isBooking: false, error: e);
      return null;
    }
  }

  /// PATCH /api/appointments/{id}/status
  Future<bool> updateStatus(int id, String status) async {
    state = state.copyWith(isUpdating: true, clearError: true);
    try {
      final updated = await _repo.updateStatus(id, status);
      state = state.copyWith(
        isUpdating: false,
        queue: state.queue.map((e) => e.id == id ? updated : e).toList(),
        message: 'Status updated to $status',
      );
      return true;
    } catch (e) {
      state = state.copyWith(isUpdating: false, error: e);
      return false;
    }
  }

  void clearMessage() => state = state.copyWith(message: null);
}

final appointmentViewModelProvider =
    NotifierProvider<AppointmentViewModel, AppointmentState>(AppointmentViewModel.new);
