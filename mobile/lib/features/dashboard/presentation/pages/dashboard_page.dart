import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/dashboard_repository.dart';
import '../cubit/dashboard_cubit.dart';
import '../cubit/dashboard_state.dart';

/// Dashboard Page Widget
///
/// Displays vessel dashboard statistics including trips, notifications, and documents.
/// Requires a valid vesselId to be passed from parent widget.
class DashboardPage extends StatelessWidget {
  final String vesselId;

  const DashboardPage({
    super.key,
    required this.vesselId, // ← Required, no default
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DashboardCubit(
        repository: DashboardRepository(), // ← Uses Dio singleton
      )..loadDashboardStats(vesselId), // ← Only vesselId, no userId
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) {
        if (state is DashboardLoading) {
          return const SizedBox(
            height: 100,
            child: Center(
              child: CircularProgressIndicator(
                color: Color(0xFF5A8DEE),
                strokeWidth: 2.5,
              ),
            ),
          );
        }

        if (state is DashboardError) {
          return SizedBox(
            height: 100,
            child: Center(
              child: Text(
                state.message,
                style: const TextStyle(color: Color(0xFF718096)),
              ),
            ),
          );
        }

        if (state is! DashboardLoaded) {
          return const SizedBox.shrink();
        }

        final stats = state.stats;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Compact Active Trip Banner (if exists)
            if (stats.hasActiveTrip) ...[
              _buildCompactActiveTripBanner(context, stats),
              const SizedBox(height: 12),
            ],

            // Horizontal Scrolling Stats
            _buildHorizontalStats(context, stats),
          ],
        );
      },
    );
  }

  /// Compact Active Trip Banner - Height ~50-60px
  Widget _buildCompactActiveTripBanner(BuildContext context, stats) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF5A8DEE).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF5A8DEE).withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF5A8DEE),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.sailing, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),

          // Trip Name
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  stats.currentTripName ?? 'Chuyến đi',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A202C),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Còn ${stats.tripDaysRemaining} ngày',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF718096),
                  ),
                ),
              ],
            ),
          ),

          // Status Chip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Đang đi',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Horizontal Scrolling Stats - Height ~80-100px
  Widget _buildHorizontalStats(BuildContext context, stats) {
    return SizedBox(
      height: 90,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildCompactStatCard(
              icon: Icons.explore,
              label: 'Chuyến đi',
              value: stats.totalTrips.toString(),
              color: const Color(0xFF5A8DEE),
            ),
            const SizedBox(width: 10),
            _buildCompactStatCard(
              icon: Icons.phishing,
              label: 'Phiên khai thác',
              value: stats.activeFishingSessions.toString(),
              color: const Color(0xFF10B981),
            ),
            const SizedBox(width: 10),
            _buildCompactStatCard(
              icon: Icons.notifications,
              label: 'Thông báo',
              value: stats.unreadNotifications.toString(),
              color: const Color(0xFFF59E0B),
            ),
            const SizedBox(width: 10),
            _buildCompactStatCard(
              icon: Icons.description,
              label: 'Giấy tờ',
              value: stats.expiringDocuments.toString(),
              color: stats.expiringDocuments > 0
                  ? const Color(0xFFEF4444)
                  : const Color(0xFF718096),
            ),
          ],
        ),
      ),
    );
  }

  /// Compact Stat Card - Width ~100px, Height ~80px
  Widget _buildCompactStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icon
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 4),

          // Value
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A202C),
            ),
          ),
          const SizedBox(height: 2),

          // Label
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: Color(0xFF718096)),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
