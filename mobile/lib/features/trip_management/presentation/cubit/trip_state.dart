import 'package:equatable/equatable.dart';
import '../../data/models/trip_model.dart';

abstract class TripState extends Equatable {
  const TripState();

  @override
  List<Object?> get props => [];
}

class TripInitial extends TripState {}

class TripLoading extends TripState {}

class TripLoaded extends TripState {
  final List<TripModel> trips;
  final TripModel? currentTrip;

  const TripLoaded({
    required this.trips,
    this.currentTrip,
  });

  @override
  List<Object?> get props => [trips, currentTrip];
}

class TripCreating extends TripState {}

class TripCreated extends TripState {
  final TripModel trip;
  final List<TripModel> trips;

  const TripCreated({
    required this.trip,
    required this.trips,
  });

  @override
  List<Object?> get props => [trip, trips];
}

class TripError extends TripState {
  final String message;

  const TripError({required this.message});

  @override
  List<Object?> get props => [message];
}
