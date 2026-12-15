import 'package:flutter/material.dart';

/// Simple crew display widget for trip details
/// Shows list of crew members assigned to the trip
class TripCrewSection extends StatelessWidget {
  final String tripId;
  final bool canManage; // Can add/remove crew

  const TripCrewSection({
    Key? key,
    required this.tripId,
    this.canManage = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.people, color: Color(0xFF5A8DEE), size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Thuyền viên',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A202C),
                    ),
                  ),
                ],
              ),
              if (canManage)
                TextButton.icon(
                  onPressed: () {
                    // TODO: Open crew management
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Tính năng quản lý thuyền viên đang phát triển',
                        ),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('Quản lý'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF5A8DEE),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          // Placeholder for crew list
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.people_outline,
                  size: 48,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 8),
                Text(
                  'Danh sách thuyền viên sẽ hiển thị ở đây',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  'Tích hợp với API crew assignment',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
