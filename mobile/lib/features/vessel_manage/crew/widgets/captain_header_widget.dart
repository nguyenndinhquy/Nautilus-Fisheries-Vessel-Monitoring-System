import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/data/models/user_model.dart';
import '../../data/models/crew_member_model.dart';
import '../../presentation/cubit/crew_cubit.dart';
import '../../presentation/cubit/crew_state.dart';
import 'role_badge_widget.dart';

import '../../../../core/services/token_service.dart';

/// Widget hiển thị thông tin Thuyền trưởng quản lý
class CaptainHeaderWidget extends StatelessWidget {
  final UserModel? captain;
  final List<CrewMemberModel> crewMembers;
  final String vesselId;

  const CaptainHeaderWidget({
    super.key,
    this.captain,
    required this.crewMembers,
    required this.vesselId,
  });

  Future<bool> _isOwner() async {
    try {
      final tokenService = TokenService();
      final userRole = await tokenService.getUserRole();
      return userRole?.toLowerCase() == 'owner';
    } catch (e) {
      return false;
    }
  }

  Future<void> _showAssignCaptainDialog(BuildContext context) async {
    if (crewMembers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng thêm thuyền viên trước'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }

    // Check if user is owner
    final isOwner = await _isOwner();
    if (!isOwner) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Chỉ chủ tàu mới có quyền gán thuyền trưởng quản lý'),
            backgroundColor: Color(0xFFEF4444),
          ),
        );
      }
      return;
    }

    if (context.mounted) {
      final selectedCrew = await showDialog<CrewMemberModel>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text(
            'Chọn thuyền trưởng quản lý',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          contentPadding: const EdgeInsets.fromLTRB(0, 20, 0, 0),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: crewMembers.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final crew = crewMembers[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFFEBF5FF),
                    child: Text(
                      crew.name[0].toUpperCase(),
                      style: const TextStyle(
                        color: Color(0xFF5A8DEE),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    crew.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  subtitle: Row(
                    children: [
                      if (crew.role != null) ...[
                        RoleBadgeWidget(role: crew.role!, fontSize: 11),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          crew.position,
                          style: const TextStyle(fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  onTap: () => Navigator.of(context).pop(crew),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Hủy'),
            ),
          ],
        ),
      );

      if (selectedCrew != null && context.mounted) {
        // Confirm selection
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Xác nhận'),
            content: Text(
              'Gán ${selectedCrew.name} làm thuyền trưởng quản lý?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Hủy'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5A8DEE),
                ),
                child: const Text('Xác nhận'),
              ),
            ],
          ),
        );

        if (confirmed == true && context.mounted) {
          context.read<CrewCubit>().assignCaptain(
            vesselId: vesselId,
            crewMemberId: selectedCrew.id,
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CrewCubit, CrewState>(
      listener: (context, state) {
        if (state is CaptainAssigned) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Đã gán thuyền trưởng quản lý'),
              backgroundColor: Color(0xFF10B981),
            ),
          );
        }
      },
      child: Container(
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF3B82F6), Color(0xFF2563EB)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF3B82F6).withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: captain != null
            ? _buildCaptainInfo(context)
            : _buildNoCaptain(context),
      ),
    );
  }

  Widget _buildCaptainInfo(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
            ),
            child: const Icon(Icons.person, color: Color(0xFF3B82F6), size: 32),
          ),
          const SizedBox(width: 16),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'THUYỀN TRƯỞNG QUẢN LÝ',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // Name
                Text(
                  captain!.fullName ?? 'Thuyền trưởng',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                // Phone
                if (captain!.phone != null)
                  Row(
                    children: [
                      const Icon(Icons.phone, color: Colors.white, size: 14),
                      const SizedBox(width: 6),
                      Text(
                        captain!.phone!,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoCaptain(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Icon(Icons.person_add_outlined, color: Colors.white, size: 48),
          const SizedBox(height: 12),
          const Text(
            'Chưa có thuyền trưởng quản lý',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Chọn một thuyền viên làm thuyền trưởng quản lý',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => _showAssignCaptainDialog(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF3B82F6),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Gán thuyền trưởng',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
