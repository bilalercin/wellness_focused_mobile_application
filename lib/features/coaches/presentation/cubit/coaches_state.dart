import 'package:equatable/equatable.dart';

import '../../domain/coach.dart';

enum CoachesStatus { initial, loading, loaded, failure }

class CoachesState extends Equatable {
  const CoachesState({
    this.status = CoachesStatus.initial,
    this.coaches = const [],
    this.errorMessage,
  });

  final CoachesStatus status;
  final List<Coach> coaches;
  final String? errorMessage;

  CoachesState copyWith({
    CoachesStatus? status,
    List<Coach>? coaches,
    String? errorMessage,
  }) {
    return CoachesState(
      status: status ?? this.status,
      coaches: coaches ?? this.coaches,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, coaches, errorMessage];
}
