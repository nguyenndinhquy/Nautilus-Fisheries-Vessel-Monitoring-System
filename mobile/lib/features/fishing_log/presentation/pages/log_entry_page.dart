import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../cubit/fishing_log_cubit.dart';
import '../../data/models/fishing_log_model.dart';
import '../../data/repositories/fishing_log_repository.dart';
import '../../data/datasources/fishing_log_api.dart';
import 'package:quanlytauca/core/database/database_helper.dart';
import 'package:quanlytauca/core/services/token_service.dart';
import 'package:dio/dio.dart';

class LogEntryPage extends StatefulWidget {
  final String tripId;

  const LogEntryPage({super.key, required this.tripId});

  @override
  State<LogEntryPage> createState() => _LogEntryPageState();
}

class _LogEntryPageState extends State<LogEntryPage> {
  final _formKey = GlobalKey<FormState>();
  final _weightController = TextEditingController();
  final _notesController = TextEditingController();

  String? _selectedSpecies;
  double? _latitude;
  double? _longitude;
  bool _isLoadingLocation = false;
  String _locationStatus = '';
  File? _photoFile;

  // Common fish species codes
  final List<Map<String, String>> _species = [
    {'code': 'TUN', 'name': 'Cá Ngừ'},
    {'code': 'SWO', 'name': 'Cá Kiếm'},
    {'code': 'RED', 'name': 'Cá Hồng'},
    {'code': 'MAC', 'name': 'Cá Thu'},
    {'code': 'SQD', 'name': 'Mực'},
    {'code': 'OTH', 'name': 'Khác'},
  ];

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  @override
  void dispose() {
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoadingLocation = true;
      _locationStatus = 'Đang lấy tọa độ...';
    });

    try {
      // Check permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _locationStatus = 'Quyền truy cập vị trí bị từ chối';
            _isLoadingLocation = false;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _locationStatus = 'Vui lòng bật quyền truy cập vị trí trong cài đặt';
          _isLoadingLocation = false;
        });
        return;
      }

      // Get position
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _locationStatus =
            '✅ ${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}';
        _isLoadingLocation = false;
      });

      print('📍 GPS location: $_latitude, $_longitude');
    } catch (e) {
      setState(() {
        _locationStatus = 'Lỗi khi lấy vị trí: $e';
        _isLoadingLocation = false;
      });
      print('❌ GPS error: $e');
    }
  }

  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _photoFile = File(image.path);
        });
        print('📷 Photo captured: ${image.path}');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi khi chụp ảnh: $e'),
            backgroundColor: const Color(0xFFEF4444),
          ),
        );
      }
      print('❌ Image picker error: $e');
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      if (_latitude == null || _longitude == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('⚠️ Vui lòng đợi lấy tọa độ GPS'),
            backgroundColor: Color(0xFFF59E0B),
          ),
        );
        return;
      }

      final log = FishingLogModel.createNew(
        tripId: widget.tripId,
        speciesCode: _selectedSpecies,
        catchWeightKg: double.tryParse(_weightController.text),
        latitude: _latitude,
        longitude: _longitude,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        localPhotoPath: _photoFile?.path,
      );

      context.read<FishingLogCubit>().addLog(log, _photoFile);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => FishingLogCubit(
        repository: FishingLogRepository(
          api: FishingLogApi(dio: Dio(), tokenService: TokenService()),
          databaseHelper: DatabaseHelper(),
        ),
      ),
      child: BlocListener<FishingLogCubit, FishingLogState>(
        listener: (context, state) {
          if (state is FishingLogOperationSuccess) {
            Navigator.pop(context, true);
          } else if (state is FishingLogError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: const Color(0xFFEF4444),
              ),
            );
          }
        },
        child: Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
          appBar: AppBar(
            title: const Text(
              'Ghi nhật ký mới',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF1A202C),
            elevation: 0,
          ),
          body: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // GPS Location Card
                _buildGPSCard(),
                const SizedBox(height: 20),

                // Species Selection
                _buildSpeciesDropdown(),
                const SizedBox(height: 16),

                // Weight Input
                _buildWeightInput(),
                const SizedBox(height: 16),

                // Photo Section
                _buildPhotoSection(),
                const SizedBox(height: 16),

                // Notes
                _buildNotesInput(),
                const SizedBox(height: 24),

                // Submit Button
                _buildSubmitButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGPSCard() {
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
              Icon(
                _isLoadingLocation
                    ? Icons.location_searching
                    : (_latitude != null
                          ? Icons.location_on
                          : Icons.location_off),
                color: _latitude != null
                    ? const Color(0xFF10B981)
                    : const Color(0xFF9CA3AF),
              ),
              const SizedBox(width: 8),
              const Text(
                'Tọa độ GPS',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A202C),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _locationStatus,
            style: TextStyle(
              fontSize: 13,
              color: _latitude != null
                  ? const Color(0xFF10B981)
                  : const Color(0xFF718096),
            ),
          ),
          if (_isLoadingLocation) ...[
            const SizedBox(height: 8),
            const LinearProgressIndicator(
              color: Color(0xFF5A8DEE),
              backgroundColor: Color(0xFFE2E8F0),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSpeciesDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedSpecies,
      decoration: InputDecoration(
        labelText: '🐟 Loài cá *',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
      ),
      items: _species.map((species) {
        return DropdownMenuItem(
          value: species['code'],
          child: Text(species['name']!),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedSpecies = value;
        });
      },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Vui lòng chọn loài cá';
        }
        return null;
      },
    );
  }

  Widget _buildWeightInput() {
    return TextFormField(
      controller: _weightController,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: '⚖️ Cân nặng (kg) *',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
        suffixText: 'kg',
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Vui lòng nhập cân nặng';
        }
        final weight = double.tryParse(value);
        if (weight == null || weight <= 0) {
          return 'Cân nặng phải > 0';
        }
        return null;
      },
    );
  }

  Widget _buildPhotoSection() {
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
          const Text(
            '📷 Hình ảnh',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1A202C),
            ),
          ),
          const SizedBox(height: 12),
          if (_photoFile != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                _photoFile!,
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 8),
          ],
          ElevatedButton.icon(
            onPressed: _pickImage,
            icon: const Icon(Icons.camera_alt),
            label: Text(_photoFile == null ? 'Chụp ảnh' : 'Chụp lại'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5A8DEE),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesInput() {
    return TextFormField(
      controller: _notesController,
      maxLines: 3,
      decoration: InputDecoration(
        labelText: '📝 Ghi chú (tùy chọn)',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  Widget _buildSubmitButton() {
    return BlocBuilder<FishingLogCubit, FishingLogState>(
      builder: (context, state) {
        final isLoading = state is FishingLogLoading;

        return ElevatedButton(
          onPressed: isLoading ? null : _submitForm,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF10B981),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            disabledBackgroundColor: const Color(0xFF9CA3AF),
          ),
          child: isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : const Text(
                  '💾 Lưu nhật ký',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
        );
      },
    );
  }
}
