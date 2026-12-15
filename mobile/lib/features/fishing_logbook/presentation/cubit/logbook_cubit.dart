import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import '../../data/models/fishing_session_model.dart';
import '../../data/models/catch_record_model.dart';
import '../../data/repositories/logbook_repository.dart';
import 'logbook_state.dart';

class LogbookCubit extends Cubit<LogbookState> {
  final LogbookRepository repository;
  List<FishingSessionModel> _currentSessions = [];
  String? _activeTripId;

  LogbookCubit({required this.repository}) : super(LogbookInitial());

  /// Load all sessions for a trip
  Future<void> loadSessions(String tripId, {bool useMock = false}) async {
    print(
      '📊 [LogbookCubit] loadSessions called with tripId: $tripId, useMock: $useMock',
    );
    emit(LogbookLoading());
    try {
      final sessions = useMock
          ? await repository.getMockSessions(tripId)
          : await repository.getSessions(tripId);

      _currentSessions = sessions;
      _activeTripId = tripId;

      print('✅ [LogbookCubit] Loaded ${sessions.length} sessions');
      emit(LogbookLoaded(sessions: sessions, activeTripId: tripId));
    } catch (e) {
      print('❌ [LogbookCubit] Error loading sessions: $e');
      emit(LogbookError(message: e.toString()));
    }
  }

  /// Get current GPS location
  Future<void> fetchCurrentLocation() async {
    emit(LogbookLocationLoading());
    try {
      // Check permissions
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        emit(
          const LogbookError(
            message: 'Dịch vụ định vị chưa được bật. Vui lòng bật GPS.',
          ),
        );
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          emit(const LogbookError(message: 'Quyền truy cập vị trí bị từ chối'));
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        emit(
          const LogbookError(
            message:
                'Quyền truy cập vị trí bị từ chối vĩnh viễn. Vui lòng cấp quyền trong cài đặt.',
          ),
        );
        return;
      }

      // Get current position with high accuracy settings
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10, // Update every 10 meters
        ),
      );

      emit(
        LogbookLocationLoaded(
          latitude: position.latitude,
          longitude: position.longitude,
        ),
      );
    } catch (e) {
      emit(LogbookError(message: 'Lỗi khi lấy vị trí: ${e.toString()}'));
    }
  }

  /// Create a new fishing session
  Future<void> createSession(
    FishingSessionModel session, {
    bool useMock = false,
  }) async {
    if (_activeTripId == null) {
      emit(const LogbookError(message: 'Không có chuyến đi đang hoạt động'));
      return;
    }

    emit(LogbookSaving());
    try {
      final newSession = useMock
          ? await repository.createMockSession(session)
          : await repository.createSession(session);

      _currentSessions = [newSession, ..._currentSessions];

      emit(LogbookSaved(session: newSession, sessions: _currentSessions));
    } catch (e) {
      emit(LogbookError(message: e.toString()));
    }
  }

  /// Add a catch to an existing session
  Future<void> addCatchToSession(
    String sessionId,
    CatchRecord catch_, {
    bool useMock = false,
  }) async {
    emit(LogbookSaving());
    try {
      final newCatch = useMock
          ? await repository.addMockCatch(sessionId, catch_)
          : await repository.addCatch(sessionId, catch_);

      // Update session in local list
      _currentSessions = _currentSessions.map((session) {
        if (session.id == sessionId) {
          return session.copyWith(catches: [...session.catches, newCatch]);
        }
        return session;
      }).toList();

      emit(
        LogbookLoaded(sessions: _currentSessions, activeTripId: _activeTripId),
      );
    } catch (e) {
      emit(LogbookError(message: e.toString()));
    }
  }

  /// End a fishing session
  Future<void> endSession(String sessionId, {bool useMock = false}) async {
    emit(LogbookSaving());
    try {
      final sessionToEnd = _currentSessions.firstWhere(
        (s) => s.id == sessionId,
      );

      final endedSession = useMock
          ? await repository.endMockSession(sessionId, sessionToEnd)
          : await repository.endSession(sessionId);

      _currentSessions = _currentSessions.map((session) {
        return session.id == sessionId ? endedSession : session;
      }).toList();

      emit(
        LogbookLoaded(sessions: _currentSessions, activeTripId: _activeTripId),
      );
    } catch (e) {
      emit(LogbookError(message: e.toString()));
    }
  }

  /// Delete a session
  Future<void> deleteSession(String sessionId, {bool useMock = false}) async {
    emit(LogbookSaving());
    try {
      if (useMock) {
        await repository.deleteMockSession(sessionId);
      } else {
        await repository.deleteSession(sessionId);
      }

      _currentSessions = _currentSessions
          .where((s) => s.id != sessionId)
          .toList();

      emit(
        LogbookLoaded(sessions: _currentSessions, activeTripId: _activeTripId),
      );
    } catch (e) {
      emit(LogbookError(message: e.toString()));
    }
  }

  /// Delete a catch from a session
  Future<void> deleteCatch(
    String sessionId,
    String catchId, {
    bool useMock = false,
  }) async {
    emit(LogbookSaving());
    try {
      if (!useMock) {
        await repository.deleteCatch(catchId);
      }

      _currentSessions = _currentSessions.map((session) {
        if (session.id == sessionId) {
          return session.copyWith(
            catches: session.catches.where((c) => c.id != catchId).toList(),
          );
        }
        return session;
      }).toList();

      emit(
        LogbookLoaded(sessions: _currentSessions, activeTripId: _activeTripId),
      );
    } catch (e) {
      emit(LogbookError(message: e.toString()));
    }
  }

  /// Group sessions by date for display
  Map<DateTime, List<FishingSessionModel>> groupSessionsByDate() {
    final Map<DateTime, List<FishingSessionModel>> grouped = {};

    for (final session in _currentSessions) {
      final date = DateTime(
        session.startTime.year,
        session.startTime.month,
        session.startTime.day,
      );

      if (grouped[date] == null) {
        grouped[date] = [];
      }
      grouped[date]!.add(session);
    }

    return grouped;
  }
}
