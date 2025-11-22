import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/trip_repository.dart';
import '../../data/models/trip_model.dart';
import 'trip_state.dart';

class TripCubit extends Cubit<TripState> {
  final TripRepository repository;
  List<TripModel> _currentTrips = [];
  TripModel? _activeTrip;

  TripCubit({required this.repository}) : super(TripInitial());

  /// Load all trips for a vessel
  Future<void> loadTrips(String vesselId, {bool useMock = true}) async {
    emit(TripLoading());
    try {
      final trips = useMock
          ? await repository.getMockTrips(vesselId)
          : await repository.getTrips(vesselId);
      
      _currentTrips = trips;
      _activeTrip = trips.where((t) => t.isActive).firstOrNull;

      emit(TripLoaded(
        trips: trips,
        currentTrip: _activeTrip,
      ));
    } catch (e) {
      emit(TripError(message: e.toString()));
    }
  }

  /// Create a new trip request
  Future<void> createTripRequest(
    TripModel trip, {
    bool useMock = true,
  }) async {
    // Check if there's already an active trip
    if (_activeTrip != null) {
      emit(const TripError(
        message: 'Tàu đang có chuyến đi đang hoạt động. Vui lòng hoàn thành chuyến đi hiện tại trước khi tạo chuyến mới.',
      ));
      return;
    }

    emit(TripCreating());
    try {
      final newTrip = useMock
          ? await repository.createMockTripRequest(trip)
          : await repository.createTripRequest(trip);

      // Add to current list
      _currentTrips = [newTrip, ..._currentTrips];
      _activeTrip = newTrip;

      emit(TripCreated(
        trip: newTrip,
        trips: _currentTrips,
      ));
    } catch (e) {
      emit(TripError(message: e.toString()));
    }
  }

  /// Start a trip (APPROVED → IN_PROGRESS)
  Future<void> startTrip(
    String tripId, {
    bool useMock = true,
  }) async {
    emit(TripLoading());
    try {
      final tripToStart = _currentTrips.firstWhere((t) => t.id == tripId);
      
      if (!tripToStart.isApproved) {
        emit(const TripError(
          message: 'Chỉ có thể bắt đầu chuyến đi đã được phê duyệt',
        ));
        return;
      }

      final startedTrip = useMock
          ? await repository.startMockTrip(tripId, tripToStart)
          : await repository.startTrip(tripId);

      // Update in current list
      _currentTrips = _currentTrips.map((t) {
        return t.id == tripId ? startedTrip : t;
      }).toList();

      // Set as active trip
      _activeTrip = startedTrip;

      emit(TripLoaded(
        trips: _currentTrips,
        currentTrip: _activeTrip,
      ));
    } catch (e) {
      emit(TripError(message: e.toString()));
    }
  }

  /// Complete a trip

  Future<void> completeTrip(
    String tripId, {
    bool useMock = true,
  }) async {
    emit(TripLoading());
    try {
      final tripToComplete = _currentTrips.firstWhere((t) => t.id == tripId);
      
      final completedTrip = useMock
          ? await repository.completeMockTrip(tripId, tripToComplete)
          : await repository.completeTrip(tripId);

      // Update in current list
      _currentTrips = _currentTrips.map((t) {
        return t.id == tripId ? completedTrip : t;
      }).toList();

      // Clear active trip if this was it
      if (_activeTrip?.id == tripId) {
        _activeTrip = null;
      }

      emit(TripLoaded(
        trips: _currentTrips,
        currentTrip: _activeTrip,
      ));
    } catch (e) {
      emit(TripError(message: e.toString()));
    }
  }

  /// Refresh current trip status
  Future<void> refreshCurrentTrip(String vesselId, {bool useMock = true}) async {
    try {
      final currentTrip = useMock
          ? (await repository.getMockTrips(vesselId))
              .where((t) => t.isActive)
              .firstOrNull
          : await repository.getCurrentTrip(vesselId);

      _activeTrip = currentTrip;

      emit(TripLoaded(
        trips: _currentTrips,
        currentTrip: _activeTrip,
      ));
    } catch (e) {
      // Don't emit error for refresh, just keep current state
    }
  }

  /// Get trips by status
  List<TripModel> getTripsByStatus(String status) {
    return _currentTrips.where((t) => t.status == status).toList();
  }

  /// Check if vessel can create new trip
  bool canCreateNewTrip() {
    return _activeTrip == null;
  }
}
