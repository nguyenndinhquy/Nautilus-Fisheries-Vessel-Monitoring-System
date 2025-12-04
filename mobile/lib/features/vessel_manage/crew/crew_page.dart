import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../data/repositories/crew_repository.dart';
import '../presentation/cubit/crew_cubit.dart';
import '../presentation/cubit/crew_state.dart';
import 'pages/add_crew_page.dart';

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
      )..loadCrewMembers(vesselId),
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
          child: AddCrewPage(vesselId: vesselId),
        ),
      ),
    );
    // Reload crew list after returning
    if (context.mounted) {
      context.read<CrewCubit>().loadCrewMembers(vesselId);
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
          }
        },
        builder: (context, state) {
          if (state is CrewLoading || state is CrewAdding) {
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
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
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
                        context.read<CrewCubit>().loadCrewMembers(vesselId);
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

            if (crewMembers.isEmpty) {
              return Center(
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
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(20.0),
              itemCount: crewMembers.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final member = crewMembers[index];
                const baseUrl = 'http://localhost:3000'; // TODO: Move to config

                return Container(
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
                    leading: Container(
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
                                errorWidget: (context, url, error) =>
                                    const Icon(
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
                    ),
                    title: Text(
                      member.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: Color(0xFF1A202C),
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        member.position,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF718096),
                        ),
                      ),
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.phone_outlined,
                        color: Color(0xFF10B981),
                        size: 18,
                      ),
                    ),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Gọi cho ${member.name}'),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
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
