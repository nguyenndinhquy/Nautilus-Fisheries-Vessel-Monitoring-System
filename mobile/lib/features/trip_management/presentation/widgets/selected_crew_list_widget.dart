import 'package:flutter/material.dart';
import '../../../vessel_manage/data/models/crew_member_model.dart';

/// Widget to display selected crew members with remove capability
class SelectedCrewListWidget extends StatelessWidget {
  final List<CrewMemberModel> selectedCrew;
  final Function(CrewMemberModel) onRemove;
  final VoidCallback? onAddMore;

  const SelectedCrewListWidget({
    Key? key,
    required this.selectedCrew,
    required this.onRemove,
    this.onAddMore,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with count
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(Icons.people, color: Color(0xFF5A8DEE), size: 20),
                const SizedBox(width: 8),
                Text(
                  'Thuyền viên (${selectedCrew.length} người)',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            if (onAddMore != null)
              TextButton.icon(
                onPressed: onAddMore,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Thêm'),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF5A8DEE),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),

        // Crew list or empty state
        selectedCrew.isEmpty
            ? _buildEmptyState(context)
            : _buildCrewList(context),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.people_outline, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              'Chưa chọn thuyền viên',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            ),
            if (onAddMore != null) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: onAddMore,
                icon: const Icon(Icons.add_circle_outline),
                label: const Text('Chọn thuyền viên'),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF5A8DEE),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCrewList(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: selectedCrew.length,
        separatorBuilder: (context, index) =>
            Divider(height: 1, color: Colors.grey.shade200),
        itemBuilder: (context, index) {
          final crew = selectedCrew[index];
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            leading: CircleAvatar(
              backgroundColor: const Color(0xFF5A8DEE),
              child: Text(
                crew.name[0].toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              crew.name,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(crew.position),
                Text(
                  crew.phone,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
            trailing: IconButton(
              icon: const Icon(Icons.close, color: Colors.red),
              onPressed: () => onRemove(crew),
              tooltip: 'Xóa',
            ),
          );
        },
      ),
    );
  }
}
