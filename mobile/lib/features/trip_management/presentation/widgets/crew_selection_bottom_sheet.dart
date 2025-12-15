import 'package:flutter/material.dart';
import '../../../vessel_manage/data/models/crew_member_model.dart';
import '../../../vessel_manage/data/repositories/crew_repository.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/services/token_service.dart';

/// Reusable bottom sheet for multi-selecting crew members
/// Features: Offline-first, search, pull-to-refresh, conflict detection
class CrewSelectionBottomSheet extends StatefulWidget {
  final String vesselId;
  final List<String> initialSelectedIds;
  final List<String>? conflictCrewIds; // Crew IDs with conflicts

  const CrewSelectionBottomSheet({
    Key? key,
    required this.vesselId,
    this.initialSelectedIds = const [],
    this.conflictCrewIds,
  }) : super(key: key);

  @override
  State<CrewSelectionBottomSheet> createState() =>
      _CrewSelectionBottomSheetState();
}

class _CrewSelectionBottomSheetState extends State<CrewSelectionBottomSheet> {
  late CrewRepository _crewRepo;
  List<CrewMemberModel> _allCrew = [];
  List<CrewMemberModel> _filteredCrew = [];
  Set<String> _selectedIds = {};
  bool _isLoading = true;
  bool _isRefreshing = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _crewRepo = CrewRepository(
      baseUrl: AppConfig.baseUrl,
      tokenService: TokenService(),
    );
    _selectedIds = Set.from(widget.initialSelectedIds);
    _loadCrew();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCrew() async {
    try {
      setState(() => _isLoading = true);
      final crew = await _crewRepo.getCrewMembers(widget.vesselId);
      setState(() {
        _allCrew = crew;
        _filteredCrew = crew;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi tải danh sách thuyền viên: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _forceRefresh() async {
    try {
      await _crewRepo.forceRefreshCrew(widget.vesselId);
      await _loadCrew();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Đã cập nhật danh sách'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Không thể làm mới: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _filterCrew(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredCrew = _allCrew;
      } else {
        _filteredCrew = _allCrew.where((crew) {
          return crew.name.toLowerCase().contains(query.toLowerCase()) ||
              crew.phone.toLowerCase().contains(query.toLowerCase()) ||
              crew.position.toLowerCase().contains(query.toLowerCase());
        }).toList();
      }
    });
  }

  void _toggleSelection(String crewId) {
    setState(() {
      if (_selectedIds.contains(crewId)) {
        _selectedIds.remove(crewId);
      } else {
        _selectedIds.add(crewId);
      }
    });
  }

  bool _isConflict(String crewId) {
    return widget.conflictCrewIds?.contains(crewId) ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF5A8DEE),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.people, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Chọn thuyền viên',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Đã chọn: ${_selectedIds.length} người',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: _filterCrew,
              decoration: InputDecoration(
                hintText: 'Tìm theo tên, số điện thoại...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _filterCrew('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),

          // Crew list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredCrew.isEmpty
                ? _buildEmptyState()
                : RefreshIndicator(
                    onRefresh: _forceRefresh,
                    child: ListView.builder(
                      itemCount: _filteredCrew.length,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemBuilder: (context, index) {
                        final crew = _filteredCrew[index];
                        final isSelected = _selectedIds.contains(crew.id);
                        final isConflict = _isConflict(crew.id);

                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          color: isConflict ? Colors.red.shade50 : null,
                          child: CheckboxListTile(
                            value: isSelected,
                            onChanged: isConflict
                                ? null
                                : (_) => _toggleSelection(crew.id),
                            title: Text(
                              crew.name,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: isConflict ? Colors.red.shade700 : null,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(crew.position),
                                Text(
                                  crew.phone,
                                  style: const TextStyle(fontSize: 12),
                                ),
                                if (isConflict)
                                  const Text(
                                    '⚠️ Đang tham gia chuyến đi khác',
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                              ],
                            ),
                            secondary: CircleAvatar(
                              backgroundColor: const Color(0xFF5A8DEE),
                              child: Text(
                                crew.name[0].toUpperCase(),
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),

          // Action buttons
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Hủy'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(
                        context,
                        _allCrew
                            .where((c) => _selectedIds.contains(c.id))
                            .toList(),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5A8DEE),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text('Xác nhận (${_selectedIds.length})'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isEmpty
                ? 'Chưa có thuyền viên'
                : 'Không tìm thấy kết quả',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
          ),
          const SizedBox(height: 8),
          if (_searchQuery.isEmpty)
            TextButton.icon(
              onPressed: () {
                // Navigate to add crew page
                Navigator.pop(context);
              },
              icon: const Icon(Icons.add),
              label: const Text('Thêm thuyền viên'),
            ),
        ],
      ),
    );
  }
}
