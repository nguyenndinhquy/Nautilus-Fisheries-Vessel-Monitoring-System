import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../data/models/operational_state.dart';

/// Operational Health Bar Widget (Section B)
///
/// Displays compliance status and last sync time.
/// Shows warning if sync is stale (>24 hours).
class OperationalHealthBarWidget extends StatelessWidget {
  final OperationalState state;

  const OperationalHealthBarWidget({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final isStale = state.isStaleSync;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          // Compliance Status
          Expanded(
            child: Row(
              children: [
                Icon(
                  state.isCompliant ? Icons.verified : Icons.warning,
                  color: state.isCompliant
                      ? const Color(0xFF10B981)
                      : const Color(0xFFEF4444),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  state.isCompliant ? 'Hợp lệ' : 'Không hợp lệ',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: state.isCompliant
                        ? const Color(0xFF10B981)
                        : const Color(0xFFEF4444),
                  ),
                ),
              ],
            ),
          ),

          // Divider
          Container(
            width: 1,
            height: 20,
            color: const Color(0xFFE2E8F0),
            margin: const EdgeInsets.symmetric(horizontal: 12),
          ),

          // Sync Status
          Expanded(
            child: Row(
              children: [
                Icon(
                  isStale ? Icons.sync_problem : Icons.sync,
                  color: isStale
                      ? const Color(0xFFEF4444)
                      : const Color(0xFF5A8DEE),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Đồng bộ ${timeago.format(state.lastSyncTime, locale: 'vi')}',
                    style: TextStyle(
                      fontSize: 12,
                      color: isStale
                          ? const Color(0xFFEF4444)
                          : const Color(0xFF718096),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
