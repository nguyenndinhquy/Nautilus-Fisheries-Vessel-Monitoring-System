import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/models/crew_member_model.dart';
import '../../presentation/cubit/crew_cubit.dart';
import '../pages/add_edit_crew_page.dart';
import '../pages/crew_detail_page.dart';
import 'role_badge_widget.dart';

/// Widget hiển thị từng thuyền viên trong danh sách
class CrewListItemWidget extends StatelessWidget {
  final CrewMemberModel member;
  final VoidCallback onDelete;
  final String baseUrl;
  final String vesselId;

  const CrewListItemWidget({
    super.key,
    required this.member,
    required this.onDelete,
    required this.vesselId,
    this.baseUrl = 'http://localhost:3000',
  });

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    }
  }

  void _navigateToEdit(BuildContext context) async {
    final crewCubit = context.read<CrewCubit>();
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: crewCubit,
          child: AddEditCrewPage(vesselId: vesselId, existingCrew: member),
        ),
      ),
    );
  }

  void _navigateToDetail(BuildContext context) async {
    final crewCubit = context.read<CrewCubit>();
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: crewCubit,
          child: CrewDetailPage(
            member: member,
            vesselId: vesselId,
            baseUrl: baseUrl,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(member.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Xác nhận xóa'),
            content: Text(
              'Bạn có chắc muốn xóa ${member.name} khỏi danh sách thuyền viên?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Hủy'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFEF4444),
                ),
                child: const Text('Xóa'),
              ),
            ],
          ),
        );
      },
      onDismissed: (direction) {
        onDelete();
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFEF4444),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 28),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16.0,
            vertical: 8.0,
          ),
          leading: _buildAvatar(),
          title: Text(
            member.name,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color: Color(0xFF1A202C),
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                if (member.role != null) ...[
                  RoleBadgeWidget(role: member.role!),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    member.position,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF718096),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Edit button
              InkWell(
                onTap: () => _navigateToEdit(context),
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEBF5FF),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(
                    Icons.edit_outlined,
                    color: Color(0xFF5A8DEE),
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Phone button
              InkWell(
                onTap: () => _makePhoneCall(member.phone),
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(
                    Icons.phone_outlined,
                    color: Color(0xFF10B981),
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
          onTap: () =>
              _navigateToDetail(context), // Changed: Tap to show details
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: ClipOval(
        child: member.photoUrl != null
            ? CachedNetworkImage(
                imageUrl: '$baseUrl${member.photoUrl}',
                fit: BoxFit.cover,
                placeholder: (context, url) => const Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF5A8DEE),
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => const Icon(
                  Icons.person_outline,
                  color: Color(0xFF5A8DEE),
                  size: 24,
                ),
              )
            : const Icon(
                Icons.person_outline,
                color: Color(0xFF5A8DEE),
                size: 24,
              ),
      ),
    );
  }
}
