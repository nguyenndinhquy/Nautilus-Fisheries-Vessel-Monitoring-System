import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../trip_management/data/repositories/trip_repository.dart';
import '../trip_management/presentation/cubit/trip_cubit.dart';
import '../trip_management/presentation/cubit/trip_state.dart';
import 'data/repositories/logbook_repository.dart';
import 'presentation/cubit/logbook_cubit.dart';
import 'presentation/cubit/logbook_state.dart';
import 'presentation/pages/create_session_page.dart';
import 'presentation/pages/session_details_page.dart';

class LogbookPage extends StatelessWidget {
  final String vesselId;

  const LogbookPage({super.key, this.vesselId = 'default_vessel'});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => TripCubit(
            repository: TripRepository(baseUrl: 'http://localhost:3000'),
          )..loadTrips(vesselId),
        ),
        BlocProvider(
          create: (context) => LogbookCubit(
            repository: LogbookRepository(baseUrl: 'http://localhost:3000'),
          ),
        ),
      ],
      child: const _LogbookView(),
    );
  }
}

class _LogbookView extends StatelessWidget {
  const _LogbookView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          'Nhật ký khai thác',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1A202C),
        elevation: 0,
        centerTitle: true,
      ),
      body: BlocBuilder<TripCubit, TripState>(
        builder: (context, tripState) {
          // Check if there's an active trip
          final hasActiveTrip = tripState is TripLoaded &&
              tripState.currentTrip != null &&
              tripState.currentTrip!.isInProgress &&
              tripState.currentTrip!.logbookEnabled;

          if (!hasActiveTrip) {
            return _buildLockedState(context);
          }

          // Load sessions for active trip
          final activeTripId = (tripState as TripLoaded).currentTrip!.id;
          context.read<LogbookCubit>().loadSessions(activeTripId);

          return BlocConsumer<LogbookCubit, LogbookState>(
            listener: (context, state) {
              if (state is LogbookError) {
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
              } else if (state is LogbookSaved) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Đã lưu phiên đánh cá'),
                    backgroundColor: const Color(0xFF10B981),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                );
              }
            },
            builder: (context, state) {
              if (state is LogbookLoading) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF5A8DEE),
                    strokeWidth: 2.5,
                  ),
                );
              }

              if (state is LogbookError) {
                return _buildErrorState(context, state.message);
              }

              final sessions = state is LogbookLoaded
                  ? state.sessions
                  : (state is LogbookSaved ? state.sessions : []);

              if (sessions.isEmpty) {
                return _buildEmptyState(context);
              }

              // Group sessions by date
              final groupedSessions = <DateTime, List>{};
              for (final session in sessions) {
                final date = DateTime(
                  session.startTime.year,
                  session.startTime.month,
                  session.startTime.day,
                );
                groupedSessions[date] = groupedSessions[date] ?? [];
                groupedSessions[date]!.add(session);
              }

              final sortedDates = groupedSessions.keys.toList()
                ..sort((a, b) => b.compareTo(a));

              return ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: sortedDates.length,
                itemBuilder: (context, index) {
                  final date = sortedDates[index];
                  final sessionsForDay = groupedSessions[date]!;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (index > 0) const SizedBox(height: 20),
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today,
                            size: 16,
                            color: Color(0xFF718096),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            DateFormat('dd/MM/yyyy').format(date),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF718096),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF5A8DEE).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${sessionsForDay.length} phiên',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF5A8DEE),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...sessionsForDay.map((session) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _buildSessionCard(context, session),
                          )),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: BlocBuilder<TripCubit, TripState>(
        builder: (context, state) {
          final hasActiveTrip = state is TripLoaded &&
              state.currentTrip != null &&
              state.currentTrip!.isInProgress &&
              state.currentTrip!.logbookEnabled;

          if (!hasActiveTrip) {
            return const SizedBox.shrink();
          }

          return FloatingActionButton.extended(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MultiBlocProvider(
                    providers: [
                      BlocProvider.value(
                        value: context.read<LogbookCubit>(),
                      ),
                      BlocProvider.value(
                        value: context.read<TripCubit>(),
                      ),
                    ],
                    child: const CreateSessionPage(),
                  ),
                ),
              );
            },
            backgroundColor: const Color(0xFF5A8DEE),
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add),
            label: const Text('Thêm phiên đánh cá'),
            elevation: 2,
          );
        },
      ),
    );
  }

  Widget _buildLockedState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.lock_outline,
              size: 64,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 16),
            Text(
              'Nhật ký khai thác bị khóa',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Cần có chuyến đi đang hoạt động\nđể ghi nhật ký khai thác',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade400,
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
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
              child: const Text('Quay lại'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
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
              'Chưa có phiên đánh cá nào',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Bắt đầu ghi nhận hoạt động khai thác',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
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
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF718096),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionCard(BuildContext context, session) {
    final isActive = session.isActive;

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BlocProvider.value(
              value: context.read<LogbookCubit>(),
              child: SessionDetailsPage(session: session),
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isActive
              ? const Color(0xFFEFF6FF)
              : Colors.white,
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
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isActive
                        ? const Color(0xFF5A8DEE)
                        : const Color(0xFF10B981),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.phishing,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            session.formattedStartTime,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1A202C),
                            ),
                          ),
                          if (!isActive) ...[
                            const Text(
                              ' - ',
                              style: TextStyle(
                                color: Color(0xFF718096),
                              ),
                            ),
                            Text(
                              session.formattedEndTime,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1A202C),
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (isActive)
                        const Text(
                          'Đang diễn ra',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF5A8DEE),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 14,
                  color: Colors.grey.shade400,
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildInfoChip(
                    Icons.scale,
                    '${session.totalWeight.toStringAsFixed(1)} kg',
                    const Color(0xFF10B981),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildInfoChip(
                    Icons.water_drop_outlined,
                    '${session.speciesCount} loài',
                    const Color(0xFF5A8DEE),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 14,
                  color: Color(0xFF718096),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    session.locationString,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF718096),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
