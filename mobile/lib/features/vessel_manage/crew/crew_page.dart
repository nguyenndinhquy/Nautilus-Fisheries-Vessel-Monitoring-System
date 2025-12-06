import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repositories/crew_repository.dart';
import '../presentation/cubit/crew_cubit.dart';
import '../presentation/cubit/crew_state.dart';
import 'pages/add_edit_crew_page.dart';
import 'widgets/captain_header_widget.dart';
import 'widgets/crew_list_item_widget.dart';

import '../../../core/config/app_config.dart';
import '../../../core/services/token_service.dart';

class CrewManagementPage extends StatelessWidget {
  final String vesselId;

  const CrewManagementPage({super.key, required this.vesselId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CrewCubit(
        repository: CrewRepository(
          baseUrl: AppConfig.baseUrl,
          tokenService: TokenService(),
        ),
      )..loadCrewData(vesselId), // Use new loadCrewData method
      child: _CrewManagementView(vesselId: vesselId),
    );
  }
}

class _CrewManagementView extends StatelessWidget {
  final String vesselId;

  const _CrewManagementView({required this.vesselId});

  void _showAddCrewDialog(BuildContext context) async {
    final crewCubit = context.read<CrewCubit>();
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: crewCubit,
          child: AddEditCrewPage(vesselId: vesselId), // Use AddEditCrewPage
        ),
      ),
    );
    // Reload crew list after returning
    if (context.mounted) {
      context.read<CrewCubit>().loadCrewData(vesselId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          'Thuyền viên',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1A202C),
        elevation: 0,
        centerTitle: true,
      ),
      body: BlocConsumer<CrewCubit, CrewState>(
        listener: (context, state) {
          if (state is CrewAdded) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Đã thêm thuyền viên'),
                backgroundColor: const Color(0xFF10B981),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            );
          } else if (state is CrewUpdated) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Đã cập nhật thuyền viên'),
                backgroundColor: const Color(0xFF10B981),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            );
          } else if (state is CrewDeleted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Đã xóa thuyền viên'),
                backgroundColor: const Color(0xFF10B981),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            );
          } else if (state is CrewError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: const Color(0xFFEF4444),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            );
          } else if (state is CaptainAssigned) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Đã gán thuyền trưởng quản lý thành công'),
                backgroundColor: Color(0xFF10B981),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                ),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is CrewLoading ||
              state is CrewAdding ||
              state is CrewDeleting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF5A8DEE),
                strokeWidth: 2.5,
              ),
            );
          }

          if (state is CrewError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        color: Color(0xFFFEF2F2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.error_outline,
                        size: 48,
                        color: Color(0xFFEF4444),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF718096),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 24),
                    OutlinedButton(
                      onPressed: () {
                        context.read<CrewCubit>().loadCrewData(vesselId);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF5A8DEE),
                        side: const BorderSide(color: Color(0xFF5A8DEE)),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Thử lại'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is CrewLoaded) {
            final crewMembers = state.crewMembers;
            final captain = state.assignedCaptain;

            return CustomScrollView(
              slivers: [
                // Captain Header Section
                SliverToBoxAdapter(
                  child: CaptainHeaderWidget(
                    captain: captain,
                    crewMembers: crewMembers,
                    vesselId: vesselId,
                  ),
                ),

                // Crew List Section
                if (crewMembers.isEmpty)
                  SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.people_outline,
                            size: 64,
                            color: Colors.grey.shade300,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Chưa có thuyền viên',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey.shade400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final member = crewMembers[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: CrewListItemWidget(
                            member: member,
                            baseUrl: AppConfig.baseUrl,
                            vesselId:
                                vesselId, // Pass vesselId for edit navigation
                            onDelete: () {
                              context.read<CrewCubit>().deleteCrewMember(
                                member.id,
                              );
                            },
                          ),
                        );
                      }, childCount: crewMembers.length),
                    ),
                  ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddCrewDialog(context),
        backgroundColor: const Color(0xFF5A8DEE),
        elevation: 2,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
