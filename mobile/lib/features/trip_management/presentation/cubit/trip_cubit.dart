import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/enums/trip_enums.dart';
import '../../data/repositories/trip_repository.dart';
import '../../data/models/trip_model.dart';
import 'trip_state.dart';

/// Cubit for managing trip list and operations
class TripCubit extends Cubit<TripState> {
  final TripRepository repository;
  List<TripModel> _currentTrips = [];
  TripModel? _activeTrip;

  TripCubit({required this.repository}) : super(TripInitial());

  /// Load all trips (offline-first)
  Future<void> loadTrips(String vesselId, {bool useMock = false}) async {
    emit(TripLoading());
    try {
      // New repository returns List<TripModel> directly
      final trips = await repository.getTrips();

      _currentTrips = trips;
      _activeTrip = trips.where((t) => t.isActive).firstOrNull;

      emit(TripLoaded(trips: trips, currentTrip: _activeTrip));
    } catch (e) {
      emit(TripError(message: e.toString()));
    }
  }

  /// Create a new trip request (offline-first)
  Future<void> createTripRequest(TripModel trip, {bool useMock = false}) async {
    // ✅ Validate vesselId first
    if (trip.vesselId.isEmpty || trip.vesselId == 'default_vessel') {
      emit(
        const TripError(message: '❌ Lỗi: Chưa chọn tàu (Invalid Vessel ID)'),
      );
      return;
    }

    // Check if there's already an active trip
    if (_activeTrip != null) {
      emit(
        const TripError(
          message:
              'Tàu đang có chuyến đi đang hoạt động. Vui lòng hoàn thành chuyến đi hiện tại trước khi tạo chuyến mới.',
        ),
      );
      return;
    }

    emit(TripCreating());
    try {
      // New repository returns Map<String, dynamic>
      final result = await repository.createTrip(trip);

      final success = result['success'] as bool;
      final message = result['message'] as String;

      if (success) {
        final newTrip = result['trip'] as TripModel;

        // Add to current list
        _currentTrips = [newTrip, ..._currentTrips];
        _activeTrip = newTrip;

        emit(TripCreated(trip: newTrip, trips: _currentTrips));
      } else {
        emit(TripError(message: message));
      }
    } catch (e) {
      emit(TripError(message: e.toString()));
    }
  }

  /// Start a trip (APPROVED → IN_PROGRESS)
  Future<void> startTrip(String tripId, {bool useMock = false}) async {
    emit(TripLoading());
    try {
      final tripToStart = _currentTrips.firstWhere((t) => t.id == tripId);

      if (!tripToStart.isApproved) {
        emit(
          const TripError(
            message: 'Chỉ có thể bắt đầu chuyến đi đã được phê duyệt',
          ),
        );
        return;
      }

      // Update trip status to IN_PROGRESS
      final updatedTrip = tripToStart.copyWith(
        tripStatus: TripStatus.inProgress,
        // actualDepartureDate removed - use departureTime from creation
      );

      final result = await repository.updateTrip(updatedTrip);

      if (result['success']) {
        final startedTrip = result['trip'] as TripModel;

        // Update in current list
        _currentTrips = _currentTrips.map((t) {
          return t.id == tripId ? startedTrip : t;
        }).toList();

        // Set as active trip
        _activeTrip = startedTrip;

        emit(TripLoaded(trips: _currentTrips, currentTrip: _activeTrip));
      } else {
        emit(TripError(message: result['message'] as String));
      }
    } catch (e) {
      emit(TripError(message: e.toString()));
    }
  }

  /// Complete a trip
  Future<void> completeTrip(String tripId, {bool useMock = false}) async {
    emit(TripLoading());
    try {
      final tripToComplete = _currentTrips.firstWhere((t) => t.id == tripId);

      // Update trip status to COMPLETED with actual return time
      final completedTrip = tripToComplete.copyWith(
        tripStatus: TripStatus.completed,
        actualReturnTime: DateTime.now(),
      );

      final result = await repository.updateTrip(completedTrip);

      if (result['success']) {
        final updated = result['trip'] as TripModel;

        // Update in current list
        _currentTrips = _currentTrips.map((t) {
          return t.id == tripId ? updated : t;
        }).toList();

        // Clear active trip if this was it
        if (_activeTrip?.id == tripId) {
          _activeTrip = null;
        }

        emit(TripLoaded(trips: _currentTrips, currentTrip: _activeTrip));
      } else {
        emit(TripError(message: result['message'] as String));
      }
    } catch (e) {
      emit(TripError(message: e.toString()));
    }
  }

  /// Refresh current trip status
  Future<void> refreshCurrentTrip(
    String vesselId, {
    bool useMock = false,
  }) async {
    try {
      // Just reload all trips
      await loadTrips(vesselId, useMock: useMock);
    } catch (e) {
      // Don't emit error for refresh, just keep current state
    }
  }

  /// Delete trip
  Future<void> deleteTrip(String tripId) async {
    emit(TripLoading());
    try {
      final result = await repository.deleteTrip(tripId);

      if (result['success']) {
        // Remove from current list
        _currentTrips = _currentTrips.where((t) => t.id != tripId).toList();

        // Clear active trip if it was the one deleted
        if (_activeTrip?.id == tripId) {
          _activeTrip = null;
        }

        emit(TripLoaded(trips: _currentTrips, currentTrip: _activeTrip));
      } else {
        emit(TripError(message: result['message'] as String));
      }
    } catch (e) {
      emit(TripError(message: e.toString()));
    }
  }

  /// Get trips by trip status
  List<TripModel> getTripsByStatus(TripStatus status) {
    return _currentTrips.where((t) => t.tripStatus == status).toList();
  }

  /// Check if vessel can create new trip
  bool canCreateNewTrip() {
    return _activeTrip == null;
  }
}
