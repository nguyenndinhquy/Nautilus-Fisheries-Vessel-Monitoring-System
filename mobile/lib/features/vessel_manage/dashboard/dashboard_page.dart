import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repositories/vessel_repository.dart';
import '../presentation/cubit/vessel_overview_cubit.dart';
import '../presentation/cubit/vessel_overview_state.dart';
import '../information/information_page.dart';
import '../documents/documents_page.dart';
import '../crew/crew_page.dart';

class VesselDashboardPage extends StatelessWidget {
  final String vesselId;

  const VesselDashboardPage({super.key, required this.vesselId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => VesselOverviewCubit(
        repository: VesselRepository(baseUrl: 'http://localhost:3000'),
      )..loadOverview(vesselId),
      child: _VesselDashboardView(vesselId: vesselId),
    );
  }
}

class _VesselDashboardView extends StatelessWidget {
  final String vesselId;

  const _VesselDashboardView({required this.vesselId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          'Hồ sơ tàu',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1A202C),
        elevation: 0,
        centerTitle: true,
      ),
      body: BlocBuilder<VesselOverviewCubit, VesselOverviewState>(
        builder: (context, state) {
          if (state is VesselOverviewLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF5A8DEE),
                strokeWidth: 2.5,
              ),
            );
          }

          if (state is VesselOverviewError) {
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
                        context.read<VesselOverviewCubit>().loadOverview(vesselId);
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

          if (state is VesselOverviewLoaded) {
            final overview = state.overview;

            return ListView(
              padding: const EdgeInsets.all(20.0),
              children: [
                // Vessel Info Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        overview.vesselName,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A202C),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        overview.registrationNumber,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF718096),
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Stats Row
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatItem(
                              value: overview.totalDocuments.toString(),
                              label: 'Giấy phép',
                              icon: Icons.description_outlined,
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 40,
                            color: const Color(0xFFE2E8F0),
                          ),
                          Expanded(
                            child: _buildStatItem(
                              value: overview.totalCrew.toString(),
                              label: 'Thuyền viên',
                              icon: Icons.people_outline,
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 40,
                            color: const Color(0xFFE2E8F0),
                          ),
                          Expanded(
                            child: _buildStatItem(
                              value: overview.expiringDocuments.toString(),
                              label: 'Sắp hết hạn',
                              icon: Icons.access_time_outlined,
                              valueColor: overview.expiringDocuments > 0
                                  ? const Color(0xFFF59E0B)
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Navigation Tiles
                _buildNavTile(
                  context,
                  title: 'Thông tin tàu',
                  icon: Icons.info_outline,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => VesselInformationPage(vesselId: vesselId),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                _buildNavTile(
                  context,
                  title: 'Giấy phép',
                  icon: Icons.description_outlined,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => VesselDocumentsPage(vesselId: vesselId),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                _buildNavTile(
                  context,
                  title: 'Thuyền viên',
                  icon: Icons.people_outline,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CrewManagementPage(vesselId: vesselId),
                      ),
                    );
                  },
                ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildStatItem({
    required String value,
    required String label,
    required IconData icon,
    Color? valueColor,
  }) {
    return Column(
      children: [
        Icon(
          icon,
          size: 20,
          color: const Color(0xFF718096),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: valueColor ?? const Color(0xFF1A202C),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF718096),
          ),
        ),
      ],
    );
  }

  Widget _buildNavTile(
    BuildContext context, {
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE2E8F0)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FA),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: const Color(0xFF5A8DEE),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF1A202C),
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: Color(0xFFCBD5E0),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
