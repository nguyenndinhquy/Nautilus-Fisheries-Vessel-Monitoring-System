import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/trip_repository.dart';
import '../cubit/trip_cubit.dart';
import '../cubit/trip_state.dart';
import '../../data/models/trip_model.dart';
import 'create_trip_page.dart';
import 'trip_details_page.dart';

class TripListPage extends StatelessWidget {
  final String vesselId;

  const TripListPage({super.key, this.vesselId = 'default_vessel'});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TripCubit(
        repository: TripRepository(baseUrl: 'http://localhost:3000'),
      )..loadTrips(vesselId),
      child: _TripListView(vesselId: vesselId),
    );
  }
}

class _TripListView extends StatelessWidget {
  final String vesselId;

  const _TripListView({required this.vesselId});

  Color _getStatusColor(TripModel trip) {
    switch (trip.status) {
      case 'PENDING':
        return const Color(0xFFF59E0B);
      case 'APPROVED':
        return const Color(0xFF10B981);
      case 'IN_PROGRESS':
        return const Color(0xFF5A8DEE);
      case 'REJECTED':
        return const Color(0xFFEF4444);
      case 'COMPLETED':
        return const Color(0xFF718096);
      default:
        return const Color(0xFF718096);
    }
  }

  void _navigateToCreateTrip(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CreateTripPage(vesselId: vesselId),
      ),
    );

    if (result == true && context.mounted) {
      context.read<TripCubit>().loadTrips(vesselId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          'Quản lý chuyến đi',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1A202C),
        elevation: 0,
        centerTitle: true,
      ),
      body: BlocConsumer<TripCubit, TripState>(
        listener: (context, state) {
          if (state is TripCreated) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Đã gửi yêu cầu chuyến đi'),
                backgroundColor: const Color(0xFF10B981),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            );
          } else if (state is TripError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: const Color(0xFFEF4444),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is TripLoading || state is TripCreating) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF5A8DEE),
                strokeWidth: 2.5,
              ),
            );
          }

          if (state is TripError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        color: Color(0xFFFEF2F2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.error_outline,
                        size: 48,
                        color: Color(0xFFEF4444),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF718096),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 24),
                    OutlinedButton(
                      onPressed: () {
                        context.read<TripCubit>().loadTrips(vesselId);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF5A8DEE),
                        side: const BorderSide(color: Color(0xFF5A8DEE)),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Thử lại'),
                    ),
                  ],
                ),
              ),
            );
          }

          final trips = state is TripLoaded
              ? state.trips
              : (state is TripCreated ? state.trips : <TripModel>[]);
          final currentTrip = state is TripLoaded ? state.currentTrip : null;

          if (trips.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.sailing_outlined,
                      size: 64,
                      color: Colors.grey.shade300,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Chưa có chuyến đi nào',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade400,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () => _navigateToCreateTrip(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF5A8DEE),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                      child: const Text('Tạo chuyến đi mới'),
                    ),
                  ],
                ),
              ),
            );
          }

          // Separate trips by status
          final pendingTrips = trips.where((t) => t.isPending).toList();
          final approvedTrips = trips.where((t) => t.isApproved).toList();
          final inProgressTrips = trips.where((t) => t.isInProgress).toList();
          final completedTrips = trips.where((t) => t.isCompleted).toList();
          final rejectedTrips = trips.where((t) => t.isRejected).toList();

          return ListView(
            padding: const EdgeInsets.all(20.0),
            children: [
              // Active Trip (IN_PROGRESS)
              if (inProgressTrips.isNotEmpty) ...[
                const Text(
                  'Chuyến đi hiện tại',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF718096),
                  ),
                ),
                const SizedBox(height: 12),
                ...inProgressTrips.map((trip) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildTripCard(context, trip, isActive: true),
                    )),
                const SizedBox(height: 16),
              ],

              // Approved Trips (Ready to start)
              if (approvedTrips.isNotEmpty) ...[
                const Text(
                  'Đã được phê duyệt',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF718096),
                  ),
                ),
                const SizedBox(height: 12),
                ...approvedTrips.map((trip) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildTripCard(context, trip),
                    )),
                const SizedBox(height: 16),
              ],

              // Pending Approval
              if (pendingTrips.isNotEmpty) ...[
                const Text(
                  'Chờ phê duyệt',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF718096),
                  ),
                ),
                const SizedBox(height: 12),
                ...pendingTrips.map((trip) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildTripCard(context, trip),
                    )),
                const SizedBox(height: 16),
              ],

              // Rejected Trips
              if (rejectedTrips.isNotEmpty) ...[
                const Text(
                  'Đã từ chối',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF718096),
                  ),
                ),
                const SizedBox(height: 12),
                ...rejectedTrips.map((trip) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildTripCard(context, trip),
                    )),
                const SizedBox(height: 16),
              ],

              // Completed Trips
              if (completedTrips.isNotEmpty) ...[
                const Text(
                  'Đã hoàn thành',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF718096),
                  ),
                ),
                const SizedBox(height: 12),
                ...completedTrips.map((trip) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildTripCard(context, trip),
                    )),
              ],
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToCreateTrip(context),
        backgroundColor: const Color(0xFF5A8DEE),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tạo chuyến đi'),
        elevation: 2,
      ),
    );
  }

  Widget _buildTripCard(BuildContext context, TripModel trip, {bool isActive = false}) {
    final statusColor = _getStatusColor(trip);

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TripDetailsPage(
              trip: trip,
              vesselId: vesselId,
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFEFF6FF) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive
                ? const Color(0xFF5A8DEE).withOpacity(0.3)
                : const Color(0xFFE2E8F0),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    trip.fishingArea,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A202C),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: statusColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        trip.statusText,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 14,
                  color: Color(0xFF718096),
                ),
                const SizedBox(width: 6),
                Text(
                  trip.displayDates,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF718096),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 14,
                  color: Color(0xFF718096),
                ),
                const SizedBox(width: 6),
                Text(
                  trip.departurePort,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF718096),
                  ),
                ),
                const SizedBox(width: 16),
                const Icon(
                  Icons.group_outlined,
                  size: 14,
                  color: Color(0xFF718096),
                ),
                const SizedBox(width: 6),
                Text(
                  '${trip.crewCount} người',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF718096),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
