import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repositories/vessel_repository.dart';
import '../presentation/cubit/vessel_cubit.dart';
import '../presentation/cubit/vessel_state.dart';

class VesselInformationPage extends StatelessWidget {
  final String vesselId;

  const VesselInformationPage({super.key, required this.vesselId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => VesselCubit(
        repository: VesselRepository(baseUrl: 'http://localhost:3000'),
      )..loadVesselInfo(vesselId),
      child: _VesselInformationView(vesselId: vesselId),
    );
  }
}

class _VesselInformationView extends StatelessWidget {
  final String vesselId;

  const _VesselInformationView({required this.vesselId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          'Thông tin tàu',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1A202C),
        elevation: 0,
        centerTitle: true,
      ),
      body: BlocBuilder<VesselCubit, VesselState>(
        builder: (context, state) {
          if (state is VesselLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF5A8DEE),
                strokeWidth: 2.5,
              ),
            );
          }

          if (state is VesselError) {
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
                        context.read<VesselCubit>().loadVesselInfo(vesselId);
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

          if (state is VesselLoaded) {
            final vessel = state.vessel;

            return ListView(
              padding: const EdgeInsets.all(20.0),
              children: [
                // Basic Information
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
                      const Text(
                        'Thông tin cơ bản',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A202C),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildInfoRow(
                        label: 'Mã số tàu',
                        value: vessel.registrationNumber,
                      ),
                      _buildDivider(),
                      _buildInfoRow(
                        label: 'Tên tàu',
                        value: vessel.name,
                      ),
                      _buildDivider(),
                      _buildInfoRow(
                        label: 'Chủ tàu',
                        value: vessel.ownerName,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Technical Details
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
                      const Text(
                        'Chi tiết kỹ thuật',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A202C),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildInfoRow(
                        label: 'Chiều dài',
                        value: '${vessel.length}m',
                      ),
                      _buildDivider(),
                      _buildInfoRow(
                        label: 'Công suất động cơ',
                        value: '${vessel.enginePower} HP',
                      ),
                      _buildDivider(),
                      _buildInfoRow(
                        label: 'Năm sản xuất',
                        value: '${vessel.manufacturingYear}',
                      ),
                    ],
                  ),
                ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildInfoRow({
    required String label,
    required String value,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF718096),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF1A202C),
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      height: 1,
      color: const Color(0xFFF1F5F9),
    );
  }
}
