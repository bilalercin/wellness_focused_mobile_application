import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/local_storage_service.dart';
import 'history_state.dart';

class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit({required LocalStorageService localStorageService})
    : _localStorageService = localStorageService,
      super(const HistoryState());

  final LocalStorageService _localStorageService;

  Future<void> loadHistory({bool showLoading = true}) async {
    if (showLoading) {
      emit(
        state.copyWith(
          status: HistoryStatus.loading,
          clearErrorMessage: true,
        ),
      );
    }

    await _refreshSessions();
  }

  Future<bool> deleteSession(String sessionId) async {
    try {
      await _localStorageService.deleteSession(sessionId);
      await _refreshSessions();
      return true;
    } catch (_) {
      emit(
        state.copyWith(
          status: HistoryStatus.failure,
          errorMessage: 'Conversation could not be deleted.',
        ),
      );
      return false;
    }
  }

  Future<void> _refreshSessions() async {
    try {
      final sessions = await _localStorageService.listSessions();
      emit(
        state.copyWith(
          status: sessions.isEmpty ? HistoryStatus.empty : HistoryStatus.loaded,
          sessions: sessions,
          clearErrorMessage: true,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: HistoryStatus.failure,
          errorMessage: 'Chat history could not be loaded.',
        ),
      );
    }
  }
}
