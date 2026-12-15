import 'package:flutter/material.dart';
import '../../data/models/dashboard_response.dart';

/// Dashboard Header Widget (Section A)
///
/// Displays vessel name and status badge.
/// Status colors: active=green, maintenance=orange, inactive=grey
class DashboardHeaderWidget extends StatelessWidget {
  final DashboardResponse response;

  const DashboardHeaderWidget({super.key, required this.response});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Vessel Name
          Expanded(
            child: Text(
              response.vesselName,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A202C),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 12),
          // Status Badge
          _buildStatusBadge(response.vesselStatus),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color backgroundColor;
    Color textColor = Colors.white;
    String label;

    switch (status) {
      case 'active':
        backgroundColor = const Color(0xFF10B981); // Green
        label = 'Hoạt động';
        break;
      case 'maintenance':
        backgroundColor = const Color(0xFFF59E0B); // Orange
        label = 'Bảo trì';
        break;
      case 'inactive':
        backgroundColor = const Color(0xFF718096); // Grey
        label = 'Không hoạt động';
        break;
      default:
        backgroundColor = const Color(0xFF718096); // Grey fallback
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}
