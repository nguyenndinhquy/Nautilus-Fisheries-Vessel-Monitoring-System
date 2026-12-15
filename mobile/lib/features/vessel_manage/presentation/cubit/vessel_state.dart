import 'package:equatable/equatable.dart';
import '../../data/models/vessel_model.dart';

abstract class VesselState extends Equatable {
  const VesselState();

  @override
  List<Object?> get props => [];
}

class VesselInitial extends VesselState {}

class VesselLoading extends VesselState {}

class VesselLoaded extends VesselState {
  final VesselModel vessel;

  const VesselLoaded({required this.vessel});

  @override
  List<Object?> get props => [vessel];
}

class VesselError extends VesselState {
  final String message;

  const VesselError({required this.message});

  @override
  List<Object?> get props => [message];
}
