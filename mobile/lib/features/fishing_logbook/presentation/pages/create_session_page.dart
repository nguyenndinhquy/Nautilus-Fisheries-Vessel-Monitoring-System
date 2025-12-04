import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/catch_record_model.dart';
import '../../data/models/fishing_session_model.dart';
import '../cubit/logbook_cubit.dart';
import '../cubit/logbook_state.dart';
import '../../../trip_management/presentation/cubit/trip_cubit.dart';
import '../../../trip_management/presentation/cubit/trip_state.dart';

class CreateSessionPage extends StatefulWidget {
  const CreateSessionPage({super.key});

  @override
  State<CreateSessionPage> createState() => _CreateSessionPageState();
}

class _CreateSessionPageState extends State<CreateSessionPage> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  final _latController = TextEditingController();
  final _lonController = TextEditingController();

  DateTime _startTime = DateTime.now();
  final List<CatchRecord> _catches = [];

  bool _isLoadingLocation = false;
  bool _hasAutoFetchedLocation = false;

  @override
  void initState() {
    super.initState();
    _autoFetchLocation();
  }

  @override
  void dispose() {
    _notesController.dispose();
    _latController.dispose();
    _lonController.dispose();
    super.dispose();
  }

  Future<void> _autoFetchLocation() async {
    if (_hasAutoFetchedLocation) return;

    setState(() => _isLoadingLocation = true);

    await context.read<LogbookCubit>().fetchCurrentLocation();

    // Listen for location result
    final state = context.read<LogbookCubit>().state;
    if (state is LogbookLocationLoaded) {
      _latController.text = state.latitude.toStringAsFixed(6);
      _lonController.text = state.longitude.toStringAsFixed(6);
      _hasAutoFetchedLocation = true;
    }

    setState(() => _isLoadingLocation = false);
  }

  Future<void> _selectStartTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _startTime,
      firstDate: DateTime.now().subtract(const Duration(days: 7)),
      lastDate: DateTime.now(),
    );

    if (date != null && mounted) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_startTime),
      );

      if (time != null) {
        setState(() {
          _startTime = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  Future<void> _addCatch() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => const _AddCatchDialog(),
    );

    if (result != null) {
      setState(() {
        _catches.add(
          CatchRecord(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            sessionId: '',
            speciesName: result['species'],
            weight: result['weight'],
            quantity: result['quantity'],
            grade: result['grade'],
          ),
        );
      });
    }
  }

  void _removeCatch(int index) {
    setState(() => _catches.removeAt(index));
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      if (_catches.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Vui lòng thêm ít nhất một loài thủy sản'),
            backgroundColor: const Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
        return;
      }

      final tripState = context.read<TripCubit>().state;
      if (tripState is! TripLoaded || tripState.currentTrip == null) {
        return;
      }

      final session = FishingSessionModel(
        id: '',
        tripId: tripState.currentTrip!.id,
        startTime: _startTime,
        latitude: double.parse(_latController.text),
        longitude: double.parse(_lonController.text),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        catches: _catches,
      );

      context.read<LogbookCubit>().createSession(session);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          'Thêm phiên đánh cá',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1A202C),
        elevation: 0,
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Time Section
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
                  const Text(
                    'Thời gian bắt đầu',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF718096),
                    ),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: _selectStartTime,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.access_time,
                            color: Color(0xFF5A8DEE),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '${_startTime.day}/${_startTime.month}/${_startTime.year} - ${_startTime.hour.toString().padLeft(2, '0')}:${_startTime.minute.toString().padLeft(2, '0')}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF1A202C),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Location Section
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
                      const Text(
                        'Vị trí đánh cá',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF718096),
                        ),
                      ),
                      const Spacer(),
                      if (_isLoadingLocation)
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF5A8DEE),
                          ),
                        )
                      else
                        TextButton.icon(
                          onPressed: _autoFetchLocation,
                          icon: const Icon(Icons.my_location, size: 16),
                          label: const Text('Lấy vị trí'),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF5A8DEE),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _latController,
                          decoration: InputDecoration(
                            labelText: 'Vĩ độ',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Bắt buộc';
                            }
                            if (double.tryParse(value) == null) {
                              return 'Số không hợp lệ';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _lonController,
                          decoration: InputDecoration(
                            labelText: 'Kinh độ',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Bắt buộc';
                            }
                            if (double.tryParse(value) == null) {
                              return 'Số không hợp lệ';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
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
                      const Text(
                        'Thủy sản đánh bắt',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF718096),
                        ),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: _addCatch,
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Thêm loài'),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF10B981),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                      ),
                    ],
                  ),
                  if (_catches.isEmpty) ...[
                    const SizedBox(height: 12),
                    Center(
                      child: Text(
                        'Chưa có thủy sản nào',
                        style: TextStyle(
                          color: Colors.grey.shade400,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ] else ...[
                    const SizedBox(height: 12),
                    ..._catches.asMap().entries.map((entry) {
                      final index = entry.key;
                      final catch_ = entry.value;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8F9FA),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      catch_.speciesName,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF1A202C),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${catch_.weight} kg${catch_.quantity != null ? ' • ${catch_.quantity} con' : ''}${catch_.grade != null ? ' • Loại ${catch_.grade}' : ''}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF718096),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: () => _removeCatch(index),
                                icon: const Icon(Icons.delete_outline),
                                color: const Color(0xFFEF4444),
                                iconSize: 20,
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Notes
            TextFormField(
              controller: _notesController,
              decoration: InputDecoration(
                labelText: 'Ghi chú (tùy chọn)',
                hintText: 'VD: Nước trong, gió nhẹ...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),

            // Submit Button
            ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5A8DEE),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Lưu phiên đánh cá',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddCatchDialog extends StatefulWidget {
  const _AddCatchDialog();

  @override
  State<_AddCatchDialog> createState() => _AddCatchDialogState();
}

class _AddCatchDialogState extends State<_AddCatchDialog> {
  final _formKey = GlobalKey<FormState>();
  final _speciesController = TextEditingController();
  final _weightController = TextEditingController();
  final _quantityController = TextEditingController();
  String? _selectedGrade;

  @override
  void dispose() {
    _speciesController.dispose();
    _weightController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: const Text('Thêm loài thủy sản'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _speciesController,
              decoration: InputDecoration(
                labelText: 'Tên loài *',
                hintText: 'VD: Cá ngừ',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              validator: (v) => v?.isEmpty ?? true ? 'Bắt buộc' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _weightController,
              decoration: InputDecoration(
                labelText: 'Khối lượng (kg) *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (v) {
                if (v?.isEmpty ?? true) return 'Bắt buộc';
                if (double.tryParse(v!) == null) return 'Số không hợp lệ';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _quantityController,
              decoration: InputDecoration(
                labelText: 'Số lượng (con)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedGrade,
              decoration: InputDecoration(
                labelText: 'Phân loại',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              items: ['A', 'B', 'C']
                  .map(
                    (g) => DropdownMenuItem(value: g, child: Text('Loại $g')),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _selectedGrade = v),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.pop(context, {
                'species': _speciesController.text.trim(),
                'weight': double.parse(_weightController.text),
                'quantity': _quantityController.text.isEmpty
                    ? null
                    : int.parse(_quantityController.text),
                'grade': _selectedGrade,
              });
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF10B981),
            foregroundColor: Colors.white,
          ),
          child: const Text('Thêm'),
        ),
      ],
    );
  }
}
