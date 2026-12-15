import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/models/current_trip.dart';

/// Action Center Widget (Section D)
///
/// Dynamic widget that shows either:
/// - Active Trip Card (if currentTrip != null)
/// - Empty State Card (if currentTrip == null)
///
/// Uses callback pattern for navigation (dumb widget approach).
class ActionCenterWidget extends StatelessWidget {
  final CurrentTrip? currentTrip;
  final VoidCallback onLogCatchPressed;
  final VoidCallback onCreateTripPressed;

  const ActionCenterWidget({
    super.key,
    required this.currentTrip,
    required this.onLogCatchPressed,
    required this.onCreateTripPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: currentTrip != null
          ? _buildActiveTripCard(context)
          : _buildEmptyStateCard(context),
    );
  }

  /// Case 1: Active Trip Card
  Widget _buildActiveTripCard(BuildContext context) {
    final trip = currentTrip!;
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF5A8DEE).withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF5A8DEE), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Icon(Icons.sailing, color: const Color(0xFF5A8DEE), size: 20),
              const SizedBox(width: 8),
              const Text(
                'Chuyến đi đang hoạt động',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF5A8DEE),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Trip Details
          _buildDetailRow(Icons.flag, 'Mã chuyến đi:', trip.tripCode),
          const SizedBox(height: 6),
          _buildDetailRow(
            Icons.location_on,
            'Cảng khởi hành:',
            trip.departurePort,
          ),
          const SizedBox(height: 6),
          _buildDetailRow(
            Icons.access_time,
            'Thời gian khởi hành:',
            dateFormat.format(trip.departureTime),
          ),
          const SizedBox(height: 16),

          // Action Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onLogCatchPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5A8DEE),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: const Icon(Icons.edit_note, size: 20),
              label: const Text(
                'Ghi Nhật Ký',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Case 2: Empty State Card
  Widget _buildEmptyStateCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1.5,
          strokeAlign: BorderSide.strokeAlignInside,
        ),
      ),
      child: Column(
        children: [
          // Icon
          Icon(
            Icons.sailing,
            size: 48,
            color: const Color(0xFF718096).withOpacity(0.5),
          ),
          const SizedBox(height: 12),

          // Text
          const Text(
            'Không có chuyến đi đang hoạt động',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Color(0xFF718096)),
          ),
          const SizedBox(height: 16),

          // Action Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onCreateTripPressed,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF5A8DEE),
                padding: const EdgeInsets.symmetric(vertical: 12),
                side: const BorderSide(color: Color(0xFF5A8DEE), width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: const Icon(Icons.add, size: 20),
              label: const Text(
                'Tạo Chuyến Đi Mới',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Helper: Build a detail row with icon
  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFF718096)),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Color(0xFF718096)),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1A202C),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
