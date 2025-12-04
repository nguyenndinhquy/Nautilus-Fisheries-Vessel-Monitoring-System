import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/trip_model.dart';
import '../../data/repositories/trip_repository.dart';
import '../../data/datasources/trip_api.dart';
import '../cubit/trip_cubit.dart';
import '../cubit/trip_state.dart';
import 'package:quanlytauca/core/database/database_helper.dart';

class CreateTripPage extends StatelessWidget {
  final String vesselId;

  const CreateTripPage({super.key, required this.vesselId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TripCubit(
        repository: TripRepository(
          tripApi: TripApi(),
          databaseHelper: DatabaseHelper(),
        ),
      ),
      child: _CreateTripForm(vesselId: vesselId),
    );
  }
}

class _CreateTripForm extends StatefulWidget {
  final String vesselId;

  const _CreateTripForm({required this.vesselId});

  @override
  State<_CreateTripForm> createState() => _CreateTripFormState();
}

class _CreateTripFormState extends State<_CreateTripForm> {
  final _formKey = GlobalKey<FormState>();
  final _fishingAreaController = TextEditingController();
  final _departurePortController = TextEditingController();
  final _crewCountController = TextEditingController();
  DateTime _plannedDepartureDate = DateTime.now().add(const Duration(days: 1));
  DateTime? _plannedReturnDate;

  @override
  void dispose() {
    _fishingAreaController.dispose();
    _departurePortController.dispose();
    _crewCountController.dispose();
    super.dispose();
  }

  Future<void> _selectDepartureDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _plannedDepartureDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: Color(0xFF5A8DEE)),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _plannedDepartureDate = picked;
        // If return date is before departure, clear it
        if (_plannedReturnDate != null &&
            _plannedReturnDate!.isBefore(picked)) {
          _plannedReturnDate = null;
        }
      });
    }
  }

  Future<void> _selectReturnDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate:
          _plannedReturnDate ??
          _plannedDepartureDate.add(const Duration(days: 7)),
      firstDate: _plannedDepartureDate,
      lastDate: _plannedDepartureDate.add(const Duration(days: 90)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: Color(0xFF5A8DEE)),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _plannedReturnDate = picked;
      });
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final trip = TripModel(
        id: '',
        vesselId: widget.vesselId,
        vesselName: 'Tàu Cá BĐ-00123', // TODO: Get from vessel info
        captainName: 'Nguyễn Văn A', // TODO: Get from auth
        status: 'PENDING',
        requestedAt: DateTime.now(),
        plannedDepartureDate: _plannedDepartureDate,
        plannedReturnDate: _plannedReturnDate,
        departurePort: _departurePortController.text.trim(),
        fishingArea: _fishingAreaController.text.trim(),
        crewMemberIds: [], // TODO: Add crew selection
        crewCount: int.parse(_crewCountController.text.trim()),
      );

      context.read<TripCubit>().createTripRequest(trip);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          'Tạo yêu cầu chuyến đi',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1A202C),
        elevation: 0,
        centerTitle: true,
      ),
      body: BlocListener<TripCubit, TripState>(
        listener: (context, state) {
          if (state is TripCreated) {
            Navigator.pop(context, true);
          } else if (state is TripError) {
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
        child: BlocBuilder<TripCubit, TripState>(
          builder: (context, state) {
            final isCreating = state is TripCreating;

            return Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  // Fishing Area
                  TextFormField(
                    controller: _fishingAreaController,
                    decoration: InputDecoration(
                      labelText: 'Khu vực khai thác *',
                      labelStyle: const TextStyle(color: Color(0xFF718096)),
                      hintText: 'VD: Vùng biển Tây Nam',
                      hintStyle: const TextStyle(color: Color(0xFFCBD5E0)),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFF5A8DEE)),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vui lòng nhập khu vực khai thác';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Departure Port
                  TextFormField(
                    controller: _departurePortController,
                    decoration: InputDecoration(
                      labelText: 'Cảng khởi hành *',
                      labelStyle: const TextStyle(color: Color(0xFF718096)),
                      hintText: 'VD: Cảng Vũng Tàu',
                      hintStyle: const TextStyle(color: Color(0xFFCBD5E0)),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFF5A8DEE)),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vui lòng nhập cảng khởi hành';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Planned Departure Date
                  InkWell(
                    onTap: _selectDepartureDate,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            color: Color(0xFF718096),
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Ngày khởi hành dự kiến *',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF718096),
                                  ),
                                ),
                                Text(
                                  '${_plannedDepartureDate.day}/${_plannedDepartureDate.month}/${_plannedDepartureDate.year}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Color(0xFF1A202C),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Planned Return Date
                  InkWell(
                    onTap: _selectReturnDate,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            color: Color(0xFF718096),
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Ngày về dự kiến',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF718096),
                                  ),
                                ),
                                Text(
                                  _plannedReturnDate != null
                                      ? '${_plannedReturnDate!.day}/${_plannedReturnDate!.month}/${_plannedReturnDate!.year}'
                                      : 'Chọn ngày về',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: _plannedReturnDate != null
                                        ? const Color(0xFF1A202C)
                                        : const Color(0xFFCBD5E0),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Crew Count
                  TextFormField(
                    controller: _crewCountController,
                    decoration: InputDecoration(
                      labelText: 'Số lượng thuyền viên *',
                      labelStyle: const TextStyle(color: Color(0xFF718096)),
                      hintText: 'VD: 10',
                      hintStyle: const TextStyle(color: Color(0xFFCBD5E0)),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFF5A8DEE)),
                      ),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vui lòng nhập số lượng thuyền viên';
                      }
                      final count = int.tryParse(value.trim());
                      if (count == null || count <= 0) {
                        return 'Số lượng phải là số dương';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 32),

                  // Submit Button
                  ElevatedButton(
                    onPressed: isCreating ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5A8DEE),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                    child: isCreating
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Gửi yêu cầu',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
