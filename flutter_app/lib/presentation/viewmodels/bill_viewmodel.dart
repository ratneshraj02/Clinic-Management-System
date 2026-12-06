// Bill ViewModel (MVVM).
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/api_response.dart';
import '../../data/models/bill_model.dart';
import '../../data/repositories/bill_repository.dart';

@immutable
class BillState {
  final List<BillModel> bills;
  final BillSummary? summary;
  final bool isLoading;
  final bool isGenerating;
  final Object? error;
  final String? message;

  const BillState({
    this.bills = const [],
    this.summary,
    this.isLoading = false,
    this.isGenerating = false,
    this.error,
    this.message,
  });

  BillState copyWith({
    List<BillModel>? bills,
    BillSummary? summary,
    bool? isLoading,
    bool? isGenerating,
    Object? error,
    String? message,
    bool clearError = false,
  }) {
    return BillState(
      bills: bills ?? this.bills,
      summary: summary ?? this.summary,
      isLoading: isLoading ?? this.isLoading,
      isGenerating: isGenerating ?? this.isGenerating,
      error: clearError ? null : (error ?? this.error),
      message: message,
    );
  }
}

class BillViewModel extends Notifier<BillState> {
  BillRepository get _repo => ref.read(billRepositoryProvider);

  @override
  BillState build() => const BillState();

  /// GET /api/bills?from=&to=
  Future<void> load({String? from, String? to}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final result = await _repo.list(from: from, to: to);
      state = state.copyWith(
        bills: result.bills,
        summary: result.summary,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e);
    }
  }

  /// POST /api/bills
  Future<bool> generate(Map<String, dynamic> body) async {
    state = state.copyWith(isGenerating: true, clearError: true);
    try {
      await _repo.generate(body);
      state = state.copyWith(isGenerating: false, message: 'Bill generated successfully');
      return true;
    } catch (e) {
      state = state.copyWith(isGenerating: false, error: e);
      return false;
    }
  }

  void clearMessage() => state = state.copyWith(message: null);
}

final billViewModelProvider =
    NotifierProvider<BillViewModel, BillState>(BillViewModel.new);
