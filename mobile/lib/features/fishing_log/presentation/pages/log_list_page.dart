import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/fishing_log_cubit.dart';
import '../../data/repositories/fishing_log_repository.dart';
import '../../data/datasources/fishing_log_api.dart';
import 'package:quanlytauca/core/database/database_helper.dart';
import 'package:quanlytauca/core/services/sync_service.dart';
import 'log_entry_page.dart';

class LogListPage extends StatelessWidget {
  final String tripId;

  const LogListPage({super.key, required this.tripId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => FishingLogCubit(
        repository: FishingLogRepository(
          api: FishingLogApi(),
          databaseHelper: DatabaseHelper(),
        ),
      )..loadLogs(tripId),
      child: _LogListView(tripId: tripId),
    );
  }
}

class _LogListView extends StatelessWidget {
  final String tripId;

  const _LogListView({required this.tripId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          'Nhật ký khai thác',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1A202C),
        elevation: 0,
        actions: [
          // Manual Sync Button with StreamBuilder
          StreamBuilder<bool>(
            stream: SyncService().isSyncingStream,
            initialData: false,
            builder: (context, syncSnapshot) {
              final isSyncing = syncSnapshot.data ?? false;

              return BlocBuilder<FishingLogCubit, FishingLogState>(
                builder: (context, state) {
                  int unsyncedCount = 0;
                  if (state is FishingLogLoaded) {
                    unsyncedCount = state.unsyncedCount;
                  }

                  if (isSyncing) {
                    // Show loading spinner during sync
                    return Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: const Color(0xFF5A8DEE),
                        ),
                      ),
                    );
                  }

                  if (unsyncedCount > 0) {
                    return IconButton(
                      icon: Badge(
                        label: Text('$unsyncedCount'),
                        backgroundColor: const Color(0xFFF59E0B),
                        child: const Icon(Icons.sync),
                      ),
                      tooltip: 'Đồng bộ ngay',
                      onPressed: () async {
                        final result = await SyncService().syncData();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(result.message),
                              backgroundColor: result.hasErrors
                                  ? const Color(0xFFEF4444)
                                  : const Color(0xFF10B981),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                          // Reload logs after sync
                          context.read<FishingLogCubit>().loadLogs(tripId);
                        }
                      },
                    );
                  }
                  return const SizedBox.shrink();
                },
              );
            },
          ),
        ],
        // Add progress indicator below AppBar when syncing
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4.0),
          child: StreamBuilder<bool>(
            stream: SyncService().isSyncingStream,
            initialData: false,
            builder: (context, snapshot) {
              final isSyncing = snapshot.data ?? false;
              return isSyncing
                  ? const LinearProgressIndicator(
                      backgroundColor: Color(0xFFE2E8F0),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Color(0xFF5A8DEE),
                      ),
                    )
                  : const SizedBox.shrink();
            },
          ),
        ),
      ),
      body: BlocConsumer<FishingLogCubit, FishingLogState>(
        listener: (context, state) {
          if (state is FishingLogOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: const Color(0xFF10B981),
                behavior: SnackBarBehavior.floating,
              ),
            );
          } else if (state is FishingLogError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: const Color(0xFFEF4444),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is FishingLogLoading) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF5A8DEE)),
            );
          }

          if (state is FishingLogError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Color(0xFFEF4444),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    state.message,
                    style: const TextStyle(color: Color(0xFF718096)),
                  ),
                ],
              ),
            );
          }

          if (state is FishingLogLoaded) {
            if (state.logs.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.note_add_outlined,
                      size: 80,
                      color: Colors.grey[300],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Chưa có nhật ký nào',
                      style: TextStyle(fontSize: 16, color: Color(0xFF718096)),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Nhấn + để thêm nhật ký',
                      style: TextStyle(fontSize: 14, color: Color(0xFF9CA3AF)),
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<FishingLogCubit>().loadLogs(tripId);
              },
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: state.logs.length,
                itemBuilder: (context, index) {
                  final log = state.logs[index];
                  return _buildLogItem(context, log);
                },
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => LogEntryPage(tripId: tripId)),
          );

          if (result == true && context.mounted) {
            context.read<FishingLogCubit>().loadLogs(tripId);
          }
        },
        backgroundColor: const Color(0xFF5A8DEE),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildLogItem(BuildContext context, log) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF10B981).withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.phishing, color: Color(0xFF10B981), size: 24),
        ),
        title: Text(
          log.speciesCode ?? 'Không rõ loài',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1A202C),
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.scale, size: 14, color: Color(0xFF718096)),
                const SizedBox(width: 4),
                Text(
                  log.displayWeight,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF718096),
                  ),
                ),
                const SizedBox(width: 16),
                const Icon(
                  Icons.access_time,
                  size: 14,
                  color: Color(0xFF718096),
                ),
                const SizedBox(width: 4),
                Text(
                  _formatTime(log.logTime),
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF718096),
                  ),
                ),
              ],
            ),
            if (log.latitude != null && log.longitude != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(
                    Icons.location_on,
                    size: 14,
                    color: Color(0xFF718096),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    log.displayLocation,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
        trailing: Icon(
          log.isSynced ? Icons.check_circle : Icons.hourglass_empty,
          color: log.isSynced
              ? const Color(0xFF10B981) // Green checkmark for synced
              : const Color(0xFFF59E0B), // Amber hourglass for unsynced
          size: 24,
        ),
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
