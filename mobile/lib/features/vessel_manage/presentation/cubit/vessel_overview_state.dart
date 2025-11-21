import 'package:equatable/equatable.dart';
import '../../data/models/vessel_overview_model.dart';

abstract class VesselOverviewState extends Equatable {
  const VesselOverviewState();

  @override
  List<Object?> get props => [];
}

class VesselOverviewInitial extends VesselOverviewState {}

class VesselOverviewLoading extends VesselOverviewState {}

class VesselOverviewLoaded extends VesselOverviewState {
  final VesselOverviewModel overview;

  const VesselOverviewLoaded({required this.overview});

  @override
  List<Object?> get props => [overview];
}

class VesselOverviewError extends VesselOverviewState {
  final String message;

  const VesselOverviewError({required this.message});

  @override
  List<Object?> get props => [message];
}
