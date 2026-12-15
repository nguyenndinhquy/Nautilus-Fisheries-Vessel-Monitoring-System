import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/models/crew_member_model.dart';
import '../../presentation/cubit/crew_cubit.dart';
import '../widgets/role_badge_widget.dart';
import 'add_edit_crew_page.dart';

class CrewDetailPage extends StatelessWidget {
  final CrewMemberModel member;
  final String vesselId;
  final String baseUrl;

  const CrewDetailPage({
    super.key,
    required this.member,
    required this.vesselId,
    this.baseUrl = 'http://localhost:3000',
  });

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    }
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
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

    if (confirmed == true && context.mounted) {
      context.read<CrewCubit>().deleteCrewMember(member.id);
      Navigator.of(context).pop(); // Return to crew list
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: CustomScrollView(
        slivers: [
          // App Bar with Photo
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: const Color(0xFF5A8DEE),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  if (member.photoUrl != null)
                    CachedNetworkImage(
                      imageUrl: '$baseUrl${member.photoUrl}',
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: const Color(0xFFF8F9FA),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFF5A8DEE),
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: const Color(0xFF5A8DEE),
                        child: const Icon(
                          Icons.person,
                          size: 100,
                          color: Colors.white,
                        ),
                      ),
                    )
                  else
                    Container(
                      color: const Color(0xFF5A8DEE),
                      child: const Icon(
                        Icons.person,
                        size: 100,
                        color: Colors.white,
                      ),
                    ),
                  // Gradient overlay
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.7),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name and Role Header
                Container(
                  padding: const EdgeInsets.all(20),
                  color: Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A202C),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          if (member.role != null) ...[
                            RoleBadgeWidget(role: member.role!, fontSize: 13),
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                            child: Text(
                              member.position,
                              style: const TextStyle(
                                fontSize: 15,
                                color: Color(0xFF718096),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Contact Information
                _buildSection(
                  title: 'Thông tin liên hệ',
                  children: [
                    _buildInfoRow(
                      icon: Icons.phone_outlined,
                      label: 'Số điện thoại',
                      value: member.phone,
                      onTap: () => _makePhoneCall(member.phone),
                      actionIcon: Icons.call,
                    ),
                    if (member.email != null && member.email!.isNotEmpty)
                      _buildInfoRow(
                        icon: Icons.email_outlined,
                        label: 'Email',
                        value: member.email!,
                      ),
                    if (member.emergencyContact != null &&
                        member.emergencyContact!.isNotEmpty)
                      _buildInfoRow(
                        icon: Icons.contact_phone_outlined,
                        label: 'Liên hệ khẩn cấp',
                        value: member.emergencyContact!,
                        onTap: () => _makePhoneCall(member.emergencyContact!),
                        actionIcon: Icons.call,
                      ),
                  ],
                ),

                const SizedBox(height: 16),

                // Personal Information
                _buildSection(
                  title: 'Thông tin cá nhân',
                  children: [
                    if (member.citizenId != null &&
                        member.citizenId!.isNotEmpty)
                      _buildInfoRow(
                        icon: Icons.badge_outlined,
                        label: 'CMND/CCCD',
                        value: member.citizenId!,
                      ),
                    if (member.dateOfBirth != null)
                      _buildInfoRow(
                        icon: Icons.cake_outlined,
                        label: 'Ngày sinh',
                        value: _formatDate(member.dateOfBirth!),
                      ),
                    if (member.address != null && member.address!.isNotEmpty)
                      _buildInfoRow(
                        icon: Icons.location_on_outlined,
                        label: 'Địa chỉ',
                        value: member.address!,
                      ),
                  ],
                ),

                const SizedBox(height: 16),

                // Certification Information
                if (member.certificationNumber != null &&
                    member.certificationNumber!.isNotEmpty)
                  _buildSection(
                    title: 'Chứng chỉ',
                    children: [
                      _buildInfoRow(
                        icon: Icons.card_membership_outlined,
                        label: 'Số chứng chỉ',
                        value: member.certificationNumber!,
                      ),
                    ],
                  ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Color(0x1A000000),
              blurRadius: 8,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Delete Button
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _confirmDelete(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFEF4444),
                  side: const BorderSide(color: Color(0xFFEF4444)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: const Icon(Icons.delete_outline, size: 20),
                label: const Text('Xóa'),
              ),
            ),
            const SizedBox(width: 12),
            // Edit Button
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                onPressed: () => _navigateToEdit(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5A8DEE),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                icon: const Icon(Icons.edit_outlined, size: 20),
                label: const Text('Chỉnh sửa thông tin'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1A202C),
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    VoidCallback? onTap,
    IconData? actionIcon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F9FA),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 20, color: const Color(0xFF5A8DEE)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF718096),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF1A202C),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            if (actionIcon != null)
              Icon(actionIcon, size: 20, color: const Color(0xFF10B981)),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
