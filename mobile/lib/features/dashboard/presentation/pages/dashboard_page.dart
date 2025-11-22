import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/dashboard_repository.dart';
import '../cubit/dashboard_cubit.dart';
import '../cubit/dashboard_state.dart';

class DashboardPage extends StatelessWidget {
  final String vesselId;
  final String userId;

  const DashboardPage({
    super.key,
    this.vesselId = 'default_vessel',
    this.userId = 'default_user',
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DashboardCubit(
        repository: DashboardRepository(baseUrl: 'http://localhost:3000'),
      )..loadDashboardStats(vesselId, userId),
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
          return const Center(
            child: CircularProgressIndicator(
              color: Color(0xFF5A8DEE),
              strokeWidth: 2.5,
            ),
          );
        }

        if (state is DashboardError) {
          return Center(
            child: Text(
              state.message,
              style: const TextStyle(color: Color(0xFF718096)),
            ),
          );
        }

        if (state is! DashboardLoaded) {
          return const SizedBox.shrink();
        }

        final stats = state.stats;

        return RefreshIndicator(
          onRefresh: () async {
            await context.read<DashboardCubit>().refreshStats(
                  stats.hasActiveTrip ? 'default_vessel' : 'default_vessel',
                  'default_user',
                );
          },
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Active Trip Card (if exists)
              if (stats.hasActiveTrip) ...[
                _buildActiveTripCard(context, stats),
                const SizedBox(height: 20),
              ],

              // Quick Stats Grid
              _buildQuickStatsGrid(context, stats),
              const SizedBox(height: 20),

              // Alerts Section (if any)
              if (stats.expiringDocuments > 0 || stats.unreadNotifications > 0) ...[
                _buildAlertsSection(context, stats),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildActiveTripCard(BuildContext context, stats) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF5A8DEE), Color(0xFF7BA5F5)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.sailing, color: Colors.white, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  stats.currentTripName ?? 'Chuyến đi',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Đang hoạt động • Còn ${stats.tripDaysRemaining} ngày',
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: stats.tripProgress,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStatsGrid(BuildContext context, stats) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.5,
      children: [
        _buildStatCard(
          icon: Icons.explore,
          label: 'Tổng chuyến đi',
          value: stats.totalTrips.toString(),
          color: const Color(0xFF5A8DEE),
        ),
        _buildStatCard(
          icon: Icons.phishing,
          label: 'Phiên đánh cá',
          value: stats.activeFishingSessions.toString(),
          color: const Color(0xFF10B981),
        ),
        _buildStatCard(
          icon: Icons.notifications,
          label: 'Thông báo',
          value: stats.unreadNotifications.toString(),
          color: const Color(0xFFF59E0B),
        ),
        _buildStatCard(
          icon: Icons.description,
          label: 'Giấy tờ cảnh báo',
          value: stats.expiringDocuments.toString(),
          color: stats.expiringDocuments > 0
              ? const Color(0xFFEF4444)
              : const Color(0xFF718096),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A202C),
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF718096),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertsSection(BuildContext context, stats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Cảnh báo',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1A202C),
          ),
        ),
        const SizedBox(height: 12),
        if (stats.expiringDocuments > 0)
          _buildAlertCard(
            icon: Icons.warning_amber_rounded,
            title: 'Giấy phép sắp hết hạn',
            subtitle: '${stats.expiringDocuments} giấy tờ cần gia hạn',
            color: const Color(0xFFF59E0B),
          ),
      ],
    );
  }

  Widget _buildAlertCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A202C),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF718096),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
