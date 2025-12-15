import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/trip_model.dart';
import '../cubit/trip_cubit.dart';
import '../cubit/trip_state.dart';
import '../widgets/trip_crew_section.dart'; // NEW: Crew section

class TripDetailsPage extends StatelessWidget {
  final TripModel trip;
  final String vesselId;

  const TripDetailsPage({
    super.key,
    required this.trip,
    required this.vesselId,
  });

  Color _getStatusColor() {
    return trip.statusColor;
  }

  Widget _buildInfoRow(String label, String value, {IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: const Color(0xFF718096)),
            const SizedBox(width: 12),
          ],
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, color: Color(0xFF718096)),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF1A202C),
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      height: 1,
      color: const Color(0xFFF1F5F9),
    );
  }

  void _startTrip(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Bắt đầu chuyến đi'),
        content: const Text(
          'Xác nhận bắt đầu chuyến đi? Nhật ký khai thác sẽ được kích hoạt.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              // Start trip and pop when state updates
              context.read<TripCubit>().startTrip(trip.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10B981),
              foregroundColor: Colors.white,
            ),
            child: const Text('Bắt đầu'),
          ),
        ],
      ),
    );
  }

  void _completeTrip(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Kết thúc chuyến đi'),
        content: const Text(
          'Bạn có chắc chắn muốn kết thúc chuyến đi này không?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              // Complete trip and pop when state updates
              context.read<TripCubit>().completeTrip(trip.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5A8DEE),
              foregroundColor: Colors.white,
            ),
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    );
  }

  void _deleteTrip(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Color(0xFFEF4444)),
            SizedBox(width: 12),
            Text('Xóa chuyến đi'),
          ],
        ),
        content: const Text(
          'Bạn có chắc chắn muốn xóa chuyến đi này? Hành động này không thể hoàn tác.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<TripCubit>().deleteTrip(trip.id);
              Navigator.pop(context, true); // Return to list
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

  void _cancelTripRequest(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Hủy yêu cầu'),
        content: const Text('Bạn có chắc chắn muốn hủy yêu cầu chuyến đi này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Không'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<TripCubit>().deleteTrip(trip.id);
              Navigator.pop(context, true); // Return to list
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
            ),
            child: const Text('Hủy yêu cầu'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          'Chi tiết chuyến đi',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1A202C),
        elevation: 0,
        centerTitle: true,
        actions: [
          // Menu button with options
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            onSelected: (value) {
              switch (value) {
                case 'delete':
                  _deleteTrip(context);
                  break;
                case 'cancel':
                  if (trip.isPending) {
                    _cancelTripRequest(context);
                  }
                  break;
              }
            },
            itemBuilder: (context) => [
              // Delete option for COMPLETED or REJECTED trips
              if (trip.isCompleted || trip.isRejected)
                const PopupMenuItem<String>(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(
                        Icons.delete_outline,
                        color: Color(0xFFEF4444),
                        size: 20,
                      ),
                      SizedBox(width: 12),
                      Text('Xóa chuyến đi'),
                    ],
                  ),
                ),
              // Cancel request for PENDING trips
              if (trip.isPending)
                const PopupMenuItem<String>(
                  value: 'cancel',
                  child: Row(
                    children: [
                      Icon(
                        Icons.cancel_outlined,
                        color: Color(0xFFEF4444),
                        size: 20,
                      ),
                      SizedBox(width: 12),
                      Text('Hủy yêu cầu'),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
      body: BlocConsumer<TripCubit, TripState>(
        listener: (context, state) {
          if (state is TripLoaded) {
            // Show success message
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Đã cập nhật trạng thái chuyến đi'),
                backgroundColor: const Color(0xFF10B981),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            );
            // Pop page to refresh list
            Navigator.pop(context, true);
          } else if (state is TripError) {
            // Show error message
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
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Status Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: statusColor.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      trip.statusText,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Trip Info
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
                      'Thông tin chuyến đi',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A202C),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // _buildInfoRow('Khu vực khai thác', trip.fishingArea),
                    // _buildDivider(),
                    _buildInfoRow(
                      'Cảng khởi hành',
                      trip.departurePort ?? 'Chưa xác định',
                    ),
                    _buildDivider(),
                    _buildInfoRow('Ngày khởi hành', trip.displayDates),
                    // TODO: crewCount removed - managed via CrewAssignment relation
                    // _buildDivider(),
                    // _buildInfoRow('Số thuyền viên', '${trip.crewCount} người'),
                    if (trip.durationInDays != null) ...[
                      _buildDivider(),
                      _buildInfoRow('Thời gian', '${trip.durationInDays} ngày'),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Vessel Info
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
                      'Thông tin tàu',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A202C),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildInfoRow(
                      'Tên tàu',
                      trip.vesselName ?? 'Chưa cập nhật',
                    ),
                    _buildDivider(),
                    _buildInfoRow(
                      'Thuyền trưởng',
                      trip.captainName ?? 'Chưa cập nhật',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Status-specific info
              // TODO: rejectionReason now stored in approvalNotes field
              if (trip.isRejected && trip.approvalNotes != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFEF4444).withOpacity(0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Color(0xFFEF4444),
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Lý do từ chối',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFEF4444),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        trip.approvalNotes ?? 'Không có lý do',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF991B1B),
                        ),
                      ),
                    ],
                  ),
                ),

              if (trip.isApproved)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF10B981).withOpacity(0.3),
                    ),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            color: Color(0xFF10B981),
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Đã được phê duyệt',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF10B981),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Chuyến đi đã được chấp thuận. Bạn có thể bắt đầu khi sẵn sàng.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF065F46),
                        ),
                      ),
                    ],
                  ),
                ),

              if (trip.isInProgress)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF5A8DEE).withOpacity(0.3),
                    ),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.sailing,
                            color: Color(0xFF5A8DEE),
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Chuyến đi đang diễn ra',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF5A8DEE),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Nhật ký khai thác đã được kích hoạt. Nhớ cập nhật nhật ký hàng ngày.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF1E40AF),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 80),
            ],
          );
        },
      ),
      bottomNavigationBar: (trip.isApproved || trip.isInProgress)
          ? Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: trip.isApproved
                    ? ElevatedButton(
                        onPressed: () => _startTrip(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Bắt đầu chuyến đi',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    : ElevatedButton(
                        onPressed: () => _completeTrip(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Kết thúc chuyến đi',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
              ),
            )
          : null,
    );
  }
}
