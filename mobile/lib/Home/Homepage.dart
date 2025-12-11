import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quanlytauca/features/trip_management/presentation/pages/trip_list_page.dart';
import 'package:quanlytauca/features/vessel_manage/dashboard/dashboard_page.dart';
import 'package:quanlytauca/features/notifications/presentation/pages/notification_page.dart';
import 'package:quanlytauca/features/notifications/presentation/cubit/notification_cubit.dart';
import 'package:quanlytauca/features/notifications/presentation/cubit/notification_state.dart';
import 'package:quanlytauca/features/notifications/data/repositories/notification_repository.dart';
import 'package:quanlytauca/features/dashboard/presentation/pages/dashboard_page.dart'
    as DashPage;
import 'package:quanlytauca/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:quanlytauca/features/dashboard/presentation/cubit/dashboard_state.dart';
import 'package:quanlytauca/features/dashboard/data/repositories/dashboard_repository.dart';
import '../features/map_weather/Maps.dart';
import '../features/fishing_logbook/logbook.dart';
import 'package:quanlytauca/features/drawer/drawer.dart';
import 'package:quanlytauca/features/vessel_manage/data/repositories/vessel_repository.dart';
import 'package:quanlytauca/core/config/app_config.dart';
import 'package:quanlytauca/core/services/token_service.dart';
import 'package:quanlytauca/core/services/vessel_selection_service.dart';
import 'package:quanlytauca/features/home/presentation/cubit/home_cubit.dart';
import 'package:quanlytauca/core/services/sync_service.dart';
import 'package:quanlytauca/features/trip_management/data/repositories/trip_repository.dart';
import 'package:quanlytauca/features/trip_management/data/datasources/trip_api.dart';
import 'package:quanlytauca/features/fishing_log/data/repositories/fishing_log_repository.dart';
import 'package:quanlytauca/features/fishing_log/data/datasources/fishing_log_api.dart';
import 'package:quanlytauca/core/database/database_helper.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  @override
  void initState() {
    super.initState();

    // 🔑 INITIALIZE SYNC SERVICE (CRITICAL FOR AUTO-SYNC)
    // This enables automatic background synchronization when network reconnects
    print('🚀 Initializing SyncService...');

    final tripRepo = TripRepository(
      tripApi: TripApi(),
      databaseHelper: DatabaseHelper(),
    );

    final logRepo = FishingLogRepository(
      api: FishingLogApi(),
      databaseHelper: DatabaseHelper(),
    );

    SyncService().init(tripRepository: tripRepo, fishingLogRepository: logRepo);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => NotificationCubit(
            repository: NotificationRepository(
              baseUrl: 'http://localhost:3000',
            ),
          )..loadNotifications('default_user'),
        ),
        BlocProvider(
          create: (context) => HomeCubit(
            repository: VesselRepository(
              baseUrl: AppConfig.baseUrl,
              tokenService: TokenService(),
            ),
          )..checkVesselAutoSelection(),
        ),
      ],
      child: const _HomepageView(),
    );
  }
}

class _HomepageView extends StatelessWidget {
  const _HomepageView();

  @override
  Widget build(BuildContext context) {
    // Handle vessel auto-selection states
    return BlocListener<HomeCubit, HomeState>(
      listener: (context, state) {
        if (state is VesselAutoSelected) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✅ Đã chọn tàu: ${state.vessel.name}'),
              backgroundColor: const Color(0xFF10B981),
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else if (state is VesselSelectionRequired) {
          _showVesselSelectionSheet(context, state.vessels);
        } else if (state is NoVesselsAssigned) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('⚠️ Bạn chưa được phân công tàu nào'),
              backgroundColor: Color(0xFFF59E0B),
              behavior: SnackBarBehavior.floating,
              duration: Duration(seconds: 5),
            ),
          );
        } else if (state is HomeError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: const Color(0xFFEF4444),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        appBar: AppBar(
          title: const Text(
            'Quản lý tàu cá',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
          ),
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF1A202C),
          elevation: 0,
          centerTitle: true,
          actions: [
            BlocBuilder<NotificationCubit, NotificationState>(
              builder: (context, state) {
                final unreadCount = state is NotificationLoaded
                    ? state.unreadCount
                    : 0;

                return Stack(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.notifications_outlined),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const NotificationPage(),
                          ),
                        );
                      },
                    ),
                    if (unreadCount > 0)
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Color(0xFFEF4444),
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 18,
                            minHeight: 18,
                          ),
                          child: Text(
                            unreadCount > 9 ? '9+' : unreadCount.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
        drawer: AppDrawer(),
        body: ListView(
          padding: const EdgeInsets.all(20.0),
          children: [
            // Minimal Compact Dashboard
            BlocBuilder<HomeCubit, HomeState>(
              builder: (context, homeState) {
                // Get vesselId from HomeCubit getter
                final vesselId = context.read<HomeCubit>().selectedVesselId;

                // Show dashboard only if vessel is selected
                if (vesselId != null) {
                  return DashPage.DashboardPage(vesselId: vesselId);
                }

                // Show placeholder if no vessel selected
                return Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.amber.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    '⚠️ Vui lòng chọn tàu để xem thông tin',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF718096)),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),

            // Vessel Status Indicator
            BlocBuilder<HomeCubit, HomeState>(
              builder: (context, homeState) {
                // Get vesselId from HomeCubit getter
                final vesselId = context.read<HomeCubit>().selectedVesselId;

                // Only show if vessel selected
                if (vesselId == null) return const SizedBox.shrink();

                return BlocProvider(
                  create: (context) => DashboardCubit(
                    repository: DashboardRepository(), // Uses Dio
                  )..loadDashboardStats(vesselId), // Only vesselId
                  child: BlocBuilder<DashboardCubit, DashboardState>(
                    builder: (context, state) {
                      if (state is DashboardLoaded) {
                        return _buildVesselStatusIndicator(
                          context,
                          state.stats,
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                );
              },
            ),
            const SizedBox(height: 20),

            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.1,
              children: [
                _buildFunctionCard(
                  context,
                  icon: Icons.explore,
                  title: 'Chuyến đi',
                  color: const Color(0xFF5A8DEE),
                  onTap: () async {
                    // Check if vessel is selected
                    final hasVessel =
                        await VesselSelectionService.hasSelectedVessel();

                    if (!hasVessel) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              '⚠️ Vui lòng chọn tàu từ "Hồ sơ tàu" trước',
                            ),
                            backgroundColor: Color(0xFFF59E0B),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                      return;
                    }

                    final vesselId =
                        await VesselSelectionService.getSelectedVesselId();
                    if (context.mounted && vesselId != null) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => TripListPage(vesselId: vesselId),
                        ),
                      );
                    }
                  },
                ),
                _buildFunctionCard(
                  context,
                  icon: Icons.phishing,
                  title: 'Nhật ký\nkhai thác',
                  color: const Color(0xFF10B981),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const LogbookPage()),
                  ),
                ),
                _buildFunctionCard(
                  context,
                  icon: Icons.map_outlined,
                  title: 'Bản đồ &\nThời tiết',
                  color: const Color(0xFF8B5CF6),
                  onTap: () => Navigator.of(
                    context,
                  ).push(MaterialPageRoute(builder: (_) => const MapsPage())),
                ),
                _buildFunctionCard(
                  context,
                  icon: Icons.directions_boat_outlined,
                  title: 'Hồ sơ tàu',
                  color: const Color(0xFFF59E0B),
                  onTap: () async {
                    // Show loading dialog
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (context) =>
                          const Center(child: CircularProgressIndicator()),
                    );

                    try {
                      // Fetch vessels
                      final tokenService = TokenService();
                      final repository = VesselRepository(
                        baseUrl: AppConfig.baseUrl,
                        tokenService: tokenService,
                      );
                      final vessels = await repository.getVessels(limit: 1);

                      // Close loading dialog
                      if (context.mounted) Navigator.pop(context);

                      if (context.mounted) {
                        if (vessels.isNotEmpty) {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => VesselDashboardPage(
                                vesselId: vessels.first.id,
                              ),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Không tìm thấy tàu nào trong hệ thống',
                              ),
                            ),
                          );
                        }
                      }
                    } catch (e) {
                      // Close loading dialog
                      if (context.mounted) Navigator.pop(context);

                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Lỗi: ${e.toString()}')),
                        );
                      }
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    ); // <- Close BlocListener here
  }

  Widget _buildFunctionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A202C),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVesselStatusIndicator(BuildContext context, stats) {
    // Determine status based on trip data
    String statusText;
    String statusDetail;
    IconData statusIcon;
    Color statusColor;
    Color bgColor;

    if (stats.hasActiveTrip) {
      switch (stats.currentTripStatus) {
        case 'IN_PROGRESS':
          statusText = 'Đang hoạt động';
          statusDetail = 'Tàu đang khai thác trên biển';
          statusIcon = Icons.sailing;
          statusColor = const Color(0xFF10B981);
          bgColor = const Color(0xFF10B981).withOpacity(0.1);
          break;
        case 'APPROVED':
          statusText = 'Đang di chuyển';
          statusDetail = 'Tàu đang di chuyển đến khu vực khai thác';
          statusIcon = Icons.directions_boat;
          statusColor = const Color(0xFF5A8DEE);
          bgColor = const Color(0xFF5A8DEE).withOpacity(0.1);
          break;
        default:
          statusText = 'Đang chuẩn bị';
          statusDetail = 'Chuyến đi sắp bắt đầu';
          statusIcon = Icons.anchor;
          statusColor = const Color(0xFFF59E0B);
          bgColor = const Color(0xFFF59E0B).withOpacity(0.1);
      }
    } else {
      statusText = 'Neo đậu';
      statusDetail = 'Tàu đang neo tại cảng';
      statusIcon = Icons.home_outlined;
      statusColor = const Color(0xFF718096);
      bgColor = const Color(0xFFE2E8F0);
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.withOpacity(0.3), width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(statusIcon, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      statusText,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  statusDetail,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF718096),
                  ),
                ),
              ],
            ),
          ),
          if (stats.hasActiveTrip)
            Icon(Icons.arrow_forward_ios, size: 16, color: statusColor),
        ],
      ),
    );
  }

  // Show vessel selection bottom sheet for users with multiple vessels
  void _showVesselSelectionSheet(BuildContext context, List vessels) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '🛥️ Chọn tàu',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A202C),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Bạn có nhiều tàu. Hãy chọn tàu để quản lý',
              style: TextStyle(fontSize: 14, color: Color(0xFF718096)),
            ),
            const SizedBox(height: 20),
            ...vessels.map(
              (vessel) =>
                  _buildVesselOption(context, bottomSheetContext, vessel),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildVesselOption(
    BuildContext homeContext,
    BuildContext sheetContext,
    vessel,
  ) {
    return InkWell(
      onTap: () {
        Navigator.pop(sheetContext);
        homeContext.read<HomeCubit>().selectVessel(vessel);
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F9FA),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF5A8DEE).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.directions_boat,
                color: Color(0xFF5A8DEE),
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vessel.name ?? 'Tàu không tên',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A202C),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    vessel.registrationNumber ?? '',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF718096),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Color(0xFF718096),
            ),
          ],
        ),
      ),
    );
  }
}
