import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/fishing_session_model.dart';
import '../../data/models/catch_record_model.dart';
import '../cubit/logbook_cubit.dart';
import '../cubit/logbook_state.dart';

class SessionDetailsPage extends StatelessWidget {
  final FishingSessionModel session;

  const SessionDetailsPage({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          'Chi tiết phiên đánh cá',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1A202C),
        elevation: 0,
        centerTitle: true,
        actions: [
          if (session.isActive)
            TextButton(
              onPressed: () => _showEndSessionDialog(context),
              child: const Text(
                'Kết thúc',
                style: TextStyle(
                  color: Color(0xFFEF4444),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          PopupMenuButton(
            icon: const Icon(Icons.more_vert),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(
                      Icons.delete_outline,
                      color: Color(0xFFEF4444),
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Xóa phiên',
                      style: TextStyle(color: Color(0xFFEF4444)),
                    ),
                  ],
                ),
              ),
            ],
            onSelected: (value) {
              if (value == 'delete') {
                _showDeleteSessionDialog(context);
              }
            },
          ),
        ],
      ),
      body: BlocListener<LogbookCubit, LogbookState>(
        listener: (context, state) {
          if (state is LogbookLoaded) {
            // Session updated/deleted, go back
            Navigator.pop(context);
          }
        },
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Status Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: session.isActive
                      ? [
                          const Color(0xFF5A8DEE).withOpacity(0.1),
                          const Color(0xFF5A8DEE).withOpacity(0.05),
                        ]
                      : [
                          const Color(0xFF10B981).withOpacity(0.1),
                          const Color(0xFF10B981).withOpacity(0.05),
                        ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: session.isActive
                      ? const Color(0xFF5A8DEE).withOpacity(0.3)
                      : const Color(0xFF10B981).withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    session.isActive
                        ? Icons.phishing
                        : Icons.check_circle_outline,
                    size: 48,
                    color: session.isActive
                        ? const Color(0xFF5A8DEE)
                        : const Color(0xFF10B981),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    session.isActive ? 'Đang diễn ra' : 'Đã hoàn thành',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: session.isActive
                          ? const Color(0xFF5A8DEE)
                          : const Color(0xFF10B981),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    session.formattedDate,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF718096),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Time Info
            _buildInfoCard(
              title: 'Thời gian',
              icon: Icons.access_time,
              children: [
                _buildInfoRow('Bắt đầu', session.formattedStartTime),
                if (!session.isActive) ...[
                  const SizedBox(height: 8),
                  _buildInfoRow('Kết thúc', session.formattedEndTime),
                  const SizedBox(height: 8),
                  _buildInfoRow(
                    'Thời lượng',
                    session.duration != null
                        ? '${session.duration!.inHours}h ${session.duration!.inMinutes % 60}m'
                        : '---',
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),

            // Location Info
            _buildInfoCard(
              title: 'Vị trí',
              icon: Icons.location_on_outlined,
              children: [
                _buildInfoRow('Vĩ độ', session.latitude.toStringAsFixed(6)),
                const SizedBox(height: 8),
                _buildInfoRow('Kinh độ', session.longitude.toStringAsFixed(6)),
              ],
            ),
            const SizedBox(height: 16),

            // Notes
            if (session.notes != null && session.notes!.isNotEmpty)
              _buildInfoCard(
                title: 'Ghi chú',
                icon: Icons.notes,
                children: [
                  Text(
                    session.notes!,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF1A202C),
                    ),
                  ),
                ],
              ),
            if (session.notes != null && session.notes!.isNotEmpty)
              const SizedBox(height: 16),

            // Catches Section
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.water_drop_outlined,
                        size: 20,
                        color: Color(0xFF5A8DEE),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Thủy sản đánh bắt',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1A202C),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Tổng: ${session.totalWeight.toStringAsFixed(1)} kg',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF10B981),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1, color: Color(0xFFE2E8F0)),
                  const SizedBox(height: 16),
                  ...session.catches.map(
                    (catch_) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildCatchCard(context, catch_),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: const Color(0xFF5A8DEE)),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A202C),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      children: [
        Text(
          '$label: ',
          style: const TextStyle(fontSize: 14, color: Color(0xFF718096)),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1A202C),
          ),
        ),
      ],
    );
  }

  Widget _buildCatchCard(BuildContext context, CatchRecord catch_) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.phishing,
              color: Color(0xFF10B981),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  catch_.speciesName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A202C),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.scale, size: 14, color: Color(0xFF718096)),
                    const SizedBox(width: 4),
                    Text(
                      '${catch_.weight} kg',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF718096),
                      ),
                    ),
                    if (catch_.quantity != null) ...[
                      const Text(
                        ' • ',
                        style: TextStyle(color: Color(0xFF718096)),
                      ),
                      const Icon(
                        Icons.numbers,
                        size: 14,
                        color: Color(0xFF718096),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${catch_.quantity} con',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF718096),
                        ),
                      ),
                    ],
                    if (catch_.grade != null) ...[
                      const Text(
                        ' • ',
                        style: TextStyle(color: Color(0xFF718096)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF5A8DEE).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Loại ${catch_.grade}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF5A8DEE),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showEndSessionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Kết thúc phiên đánh cá'),
        content: const Text('Xác nhận kết thúc phiên đánh cá này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<LogbookCubit>().endSession(session.id);
              Navigator.pop(dialogContext);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5A8DEE),
              foregroundColor: Colors.white,
            ),
            child: const Text('Kết thúc'),
          ),
        ],
      ),
    );
  }

  void _showDeleteSessionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Xóa phiên đánh cá'),
        content: const Text(
          'Bạn có chắc muốn xóa phiên đánh cá này? Thao tác này không thể hoàn tác.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<LogbookCubit>().deleteSession(session.id);
              Navigator.pop(dialogContext);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
            ),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }
}
