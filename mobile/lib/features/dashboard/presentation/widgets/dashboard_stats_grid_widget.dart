import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/models/vessel_stats.dart';

/// Dashboard Stats Grid Widget (Section C)
///
/// Displays 2x2 grid of stat cards:
/// - Catch (totalCatchWeightKg)
/// - Trips (totalTrips)
/// - Alerts (pendingNotifications with red badge if > 0)
/// - Docs (expiringDocuments with yellow background if > 0)
class DashboardStatsGridWidget extends StatelessWidget {
  final VesselStats stats;

  const DashboardStatsGridWidget({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.3,
        children: [
          // Card 1: Catch
          _buildStatCard(
            icon: Icons.phishing,
            label: 'Sản lượng năm nay',
            value:
                '${NumberFormat('#,##0.0').format(stats.totalCatchWeightKg)} kg',
            color: const Color(0xFF5A8DEE),
            backgroundColor: Colors.white,
            hasBadge: false,
          ),

          // Card 2: Trips
          _buildStatCard(
            icon: Icons.sailing,
            label: 'Tổng chuyến đi',
            value: stats.totalTrips.toString(),
            color: const Color(0xFF10B981),
            backgroundColor: Colors.white,
            hasBadge: false,
          ),

          // Card 3: Alerts (with red badge if > 0)
          _buildStatCard(
            icon: Icons.notifications,
            label: 'Thông báo',
            value: stats.pendingNotifications.toString(),
            color: const Color(0xFFF59E0B),
            backgroundColor: Colors.white,
            hasBadge: stats.pendingNotifications > 0,
            badgeColor: const Color(0xFFEF4444),
          ),

          // Card 4: Docs (with yellow background if > 0)
          _buildStatCard(
            icon: Icons.description,
            label: 'Giấy tờ sắp hết hạn',
            value: stats.expiringDocuments.toString(),
            color: const Color(0xFF718096),
            backgroundColor: stats.expiringDocuments > 0
                ? const Color(0xFFFEF3C7)
                : Colors.white,
            hasBadge: false,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required Color backgroundColor,
    required bool hasBadge,
    Color? badgeColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon with optional badge
          Stack(
            children: [
              Icon(icon, color: color, size: 24),
              if (hasBadge)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: badgeColor ?? Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
          const Spacer(),

          // Value
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A202C),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),

          // Label
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Color(0xFF718096)),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
