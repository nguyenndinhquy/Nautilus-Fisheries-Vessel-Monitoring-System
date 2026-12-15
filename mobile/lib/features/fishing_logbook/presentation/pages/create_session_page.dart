import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/catch_record_model.dart';
import '../../data/models/catch_result.dart';
import '../../data/models/fishing_session_model.dart';
import '../../data/models/species_model.dart';
import '../../data/services/species_service.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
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

  // Cache species list (load once, reuse for all catches)
  List<SpeciesModel> _speciesList = [];
  bool _isLoadingSpecies = true;

  bool _isLoadingLocation = false;
  bool _hasAutoFetchedLocation = false;

  @override
  void initState() {
    super.initState();
    _loadSpeciesOnce();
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

  /// Load species list ONCE (cached for entire session)
  Future<void> _loadSpeciesOnce() async {
    try {
      print('[CreateSession] Loading species list...');
      final species = await SpeciesService().getAllSpecies();
      if (mounted) {
        setState(() {
          _speciesList = species;
          _isLoadingSpecies = false;
        });
        print('✅[CreateSession] Cached ${species.length} species');
      }
    } catch (e) {
      print('❌[CreateSession] Error loading species: $e');
      if (mounted) {
        setState(() => _isLoadingSpecies = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi tải danh sách loài cá: $e'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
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
    // Pass pre-loaded species list to dialog
    final result = await showDialog<CatchResult>(
      context: context,
      builder: (context) => _AddCatchDialog(
        speciesList: _speciesList,
        isLoadingSpecies: _isLoadingSpecies,
      ),
    );

    if (result != null) {
      setState(() {
        _catches.add(
          result.toCatchRecord(''), // sessionId filled later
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
  final List<SpeciesModel> speciesList;
  final bool isLoadingSpecies;

  const _AddCatchDialog({
    required this.speciesList,
    required this.isLoadingSpecies,
  });

  @override
  State<_AddCatchDialog> createState() => _AddCatchDialogState();
}

class _AddCatchDialogState extends State<_AddCatchDialog> {
  final _formKey = GlobalKey<FormState>();
  final _weightController = TextEditingController();
  final _notesController = TextEditingController(); // For OTH species
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // Use parent's cached species list (no more API call)
  List<SpeciesModel> get _species => widget.speciesList;
  bool get _isLoadingSpecies => widget.isLoadingSpecies;

  String? _selectedSpeciesCode;
  bool _showNotesField = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: source,
        maxWidth: 800, // Resize for faster upload
        imageQuality: 70, // Compress to save bandwidth
      );

      if (photo != null) {
        setState(() {
          _selectedImage = File(photo.path);
        });
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi chọn ảnh: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: const Text('Thêm loài thủy sản'),
      content: _isLoadingSpecies
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(),
              ),
            )
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Species Autocomplete
                    Autocomplete<SpeciesModel>(
                      optionsBuilder: (TextEditingValue textEditingValue) {
                        if (textEditingValue.text.isEmpty) {
                          return _species; // Show all if empty
                        }
                        return _species.where((SpeciesModel option) {
                          return option.speciesName.toLowerCase().contains(
                            textEditingValue.text.toLowerCase(),
                          );
                        });
                      },
                      displayStringForOption: (SpeciesModel option) =>
                          option.speciesName,
                      onSelected: (SpeciesModel selection) {
                        setState(() {
                          _selectedSpeciesCode = selection.code;
                          _showNotesField = (selection.code == 'OTH');
                          if (!_showNotesField) {
                            _notesController.clear();
                          }
                        });
                      },
                      fieldViewBuilder:
                          (
                            context,
                            textEditingController,
                            focusNode,
                            onFieldSubmitted,
                          ) {
                            return TextFormField(
                              controller: textEditingController,
                              focusNode: focusNode,
                              onFieldSubmitted: (String value) {
                                onFieldSubmitted();
                              },
                              decoration: InputDecoration(
                                labelText: 'Loài cá *',
                                hintText: 'Nhập tên để tìm kiếm...',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                suffixIcon: const Icon(Icons.search),
                                filled: true,
                                fillColor: Colors.white,
                              ),
                              validator: (v) {
                                if (_selectedSpeciesCode == null) {
                                  return 'Vui lòng chọn loài cá từ danh sách';
                                }
                                return null;
                              },
                            );
                          },
                      // Customize dropdown view
                      optionsViewBuilder: (context, onSelected, options) {
                        return Align(
                          alignment: Alignment.topLeft,
                          child: Material(
                            elevation: 4,
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              width: 300, // Fixed width or constrain to parent
                              constraints: const BoxConstraints(maxHeight: 250),
                              child: ListView.builder(
                                padding: EdgeInsets.zero,
                                shrinkWrap: true,
                                itemCount: options.length,
                                itemBuilder: (BuildContext context, int index) {
                                  final SpeciesModel option = options.elementAt(
                                    index,
                                  );
                                  return InkWell(
                                    onTap: () => onSelected(option),
                                    child: Padding(
                                      padding: const EdgeInsets.all(16.0),
                                      child: Text(option.speciesName),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                    // Conditional Notes field for "Other" species
                    if (_showNotesField) ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _notesController,
                        decoration: InputDecoration(
                          labelText: 'Tên loài cá *',
                          hintText: 'VD: Cá chim vây vàng',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          filled: true,
                          fillColor: Colors.grey[50],
                          helperText:
                              'Nhập tên loài cá chưa có trong danh sách',
                          helperMaxLines: 2,
                        ),
                        validator: (v) {
                          if (_selectedSpeciesCode == 'OTH' &&
                              (v?.isEmpty ?? true)) {
                            return 'Vui lòng nhập tên loài cá';
                          }
                          return null;
                        },
                      ),
                    ],

                    const SizedBox(height: 12),

                    // Weight field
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
                        final weight = double.tryParse(v!);
                        if (weight == null) return 'Số không hợp lệ';
                        if (weight <= 0) return 'Phải lớn hơn 0';
                        if (weight > 10000)
                          return 'Vượt quá 10 tấn (kiểm tra lại)';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),

                    // Photo Picker Section
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Hình ảnh đính kèm:',
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            // Image Preview
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Colors.grey.shade300,
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(8),
                                color: Colors.grey.shade50,
                              ),
                              child: _selectedImage != null
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.file(
                                        _selectedImage!,
                                        fit: BoxFit.cover,
                                      ),
                                    )
                                  : Icon(
                                      Icons.image_outlined,
                                      color: Colors.grey.shade400,
                                      size: 40,
                                    ),
                            ),
                            const SizedBox(width: 16),
                            // Action Buttons
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton.icon(
                                      icon: const Icon(
                                        Icons.camera_alt,
                                        size: 18,
                                      ),
                                      label: const Text('Chụp ảnh'),
                                      onPressed: () =>
                                          _pickImage(ImageSource.camera),
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton.icon(
                                      icon: const Icon(
                                        Icons.photo_library,
                                        size: 18,
                                      ),
                                      label: const Text('Thư viện'),
                                      onPressed: () =>
                                          _pickImage(ImageSource.gallery),
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        ElevatedButton(
          onPressed: _isLoadingSpecies
              ? null
              : () {
                  if (_formKey.currentState!.validate()) {
                    // Get species name
                    final selectedSpecies = _species.firstWhere(
                      (s) => s.code == _selectedSpeciesCode,
                      orElse: () =>
                          SpeciesModel(code: 'UNK', speciesName: 'Unknown'),
                    );

                    // Return CatchResult object (type-safe!)
                    Navigator.pop(
                      context,
                      CatchResult(
                        speciesCode: _selectedSpeciesCode!,
                        speciesName: selectedSpecies.speciesName,
                        weight: double.parse(_weightController.text),
                        quantity: null, // Removed per user request
                        grade: null, // Removed per user request
                        notes: _showNotesField
                            ? _notesController.text.trim()
                            : null,
                        localPhotoPath: _selectedImage?.path,
                      ),
                    );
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
