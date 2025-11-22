import 'package:equatable/equatable.dart';
import '../../data/models/fishing_session_model.dart';

abstract class LogbookState extends Equatable {
  const LogbookState();

  @override
  List<Object?> get props => [];
}

class LogbookInitial extends LogbookState {}

class LogbookLoading extends LogbookState {}

class LogbookLoaded extends LogbookState {
  final List<FishingSessionModel> sessions;
  final String? activeTripId;

  const LogbookLoaded({
    required this.sessions,
    this.activeTripId,
  });

  @override
  List<Object?> get props => [sessions, activeTripId];
}

class LogbookSaving extends LogbookState {}

class LogbookSaved extends LogbookState {
  final FishingSessionModel session;
  final List<FishingSessionModel> sessions;

  const LogbookSaved({
    required this.session,
    required this.sessions,
  });

  @override
  List<Object?> get props => [session, sessions];
}

class LogbookError extends LogbookState {
  final String message;

  const LogbookError({required this.message});

  @override
  List<Object?> get props => [message];
}

class LogbookLocationLoading extends LogbookState {}

class LogbookLocationLoaded extends LogbookState {
  final double latitude;
  final double longitude;

  const LogbookLocationLoaded({
    required this.latitude,
    required this.longitude,
  });

  @override
  List<Object?> get props => [latitude, longitude];
}
