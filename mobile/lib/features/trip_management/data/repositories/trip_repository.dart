import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/trip_model.dart';

class TripRepository {
  final String baseUrl;
  final http.Client client;

  TripRepository({
    required this.baseUrl,
    http.Client? client,
  }) : client = client ?? http.Client();

  /// Get all trips for a vessel
  Future<List<TripModel>> getTrips(String vesselId) async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/api/vessels/$vesselId/trips'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> tripList = data['data'] ?? data;
        return tripList.map((json) => TripModel.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load trips: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching trips: $e');
    }
  }

  /// Get current active trip for a vessel
  Future<TripModel?> getCurrentTrip(String vesselId) async {
    try {
      final trips = await getTrips(vesselId);
      return trips.firstWhere(
        (trip) => trip.isActive,
        orElse: () => throw Exception('No active trip'),
      );
    } catch (e) {
      return null;
    }
  }

  /// Create a new trip request
  Future<TripModel> createTripRequest(TripModel trip) async {
    try {
      final response = await client.post(
        Uri.parse('$baseUrl/api/trips'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(trip.toJsonForCreate()),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        return TripModel.fromJson(data['data'] ?? data);
      } else {
        throw Exception('Failed to create trip: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error creating trip: $e');
    }
  }

  /// Get trip by ID
  Future<TripModel> getTripById(String tripId) async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/api/trips/$tripId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return TripModel.fromJson(data['data'] ?? data);
      } else {
        throw Exception('Failed to load trip: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching trip: $e');
    }
  }

  /// Start a trip (APPROVED → IN_PROGRESS)
  Future<TripModel> startTrip(String tripId) async {
    try {
      final response = await client.patch(
        Uri.parse('$baseUrl/api/trips/$tripId/start'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return TripModel.fromJson(data['data'] ?? data);
      } else {
        throw Exception('Failed to start trip: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error starting trip: $e');
    }
  }

  /// Complete a trip

  Future<TripModel> completeTrip(String tripId) async {
    try {
      final response = await client.patch(
        Uri.parse('$baseUrl/api/trips/$tripId/complete'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return TripModel.fromJson(data['data'] ?? data);
      } else {
        throw Exception('Failed to complete trip: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error completing trip: $e');
    }
  }

  /// Get mock trips for testing
  Future<List<TripModel>> getMockTrips(String vesselId) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    final now = DateTime.now();

    return [
      // Current trip - IN_PROGRESS
      TripModel(
        id: '1',
        vesselId: vesselId,
        vesselName: 'Tàu Cá BĐ-00123',
        captainName: 'Nguyễn Văn A',
        status: 'IN_PROGRESS',
        requestedAt: now.subtract(const Duration(days: 5)),
        approvedAt: now.subtract(const Duration(days: 4)),
        plannedDepartureDate: now.subtract(const Duration(days: 3)),
        plannedReturnDate: now.add(const Duration(days: 7)),
        actualDepartureDate: now.subtract(const Duration(days: 3)),
        departurePort: 'Cảng Vũng Tàu',
        fishingArea: 'Vùng biển Tây Nam',
        crewMemberIds: ['crew1', 'crew2', 'crew3'],
        crewCount: 10,
        tripPermitId: 'permit1',
        logbookEnabled: true,
      ),

      // Pending approval
      TripModel(
        id: '2',
        vesselId: vesselId,
        vesselName: 'Tàu Cá BĐ-00123',
        captainName: 'Nguyễn Văn A',
        status: 'PENDING',
        requestedAt: now.subtract(const Duration(hours: 2)),
        plannedDepartureDate: now.add(const Duration(days: 2)),
        plannedReturnDate: now.add(const Duration(days: 12)),
        departurePort: 'Cảng Cát Lái',
        fishingArea: 'Vùng biển Đông Nam',
        crewMemberIds: ['crew1', 'crew2'],
        crewCount: 8,
        logbookEnabled: false,
      ),

      // Approved, ready to start
      TripModel(
        id: '3',
        vesselId: vesselId,
        vesselName: 'Tàu Cá BĐ-00123',
        captainName: 'Nguyễn Văn A',
        status: 'APPROVED',
        requestedAt: now.subtract(const Duration(days: 7)),
        approvedAt: now.subtract(const Duration(days: 6)),
        plannedDepartureDate: now.add(const Duration(days: 1)),
        plannedReturnDate: now.add(const Duration(days: 15)),
        departurePort: 'Cảng Hải Phòng',
        fishingArea: 'Vùng biển Đông Bắc',
        crewMemberIds: ['crew1', 'crew2', 'crew3', 'crew4'],
        crewCount: 12,
        tripPermitId: 'permit2',
        logbookEnabled: false,
      ),

      // Completed trip
      TripModel(
        id: '4',
        vesselId: vesselId,
        vesselName: 'Tàu Cá BĐ-00123',
        captainName: 'Nguyễn Văn A',
        status: 'COMPLETED',
        requestedAt: now.subtract(const Duration(days: 30)),
        approvedAt: now.subtract(const Duration(days: 29)),
        plannedDepartureDate: now.subtract(const Duration(days: 28)),
        plannedReturnDate: now.subtract(const Duration(days: 18)),
        actualDepartureDate: now.subtract(const Duration(days: 28)),
        actualReturnDate: now.subtract(const Duration(days: 18)),
        departurePort: 'Cảng Đà Nẵng',
        fishingArea: 'Vùng biển Trung Bộ',
        crewMemberIds: ['crew1', 'crew2', 'crew3'],
        crewCount: 9,
        tripPermitId: 'permit3',
        logbookEnabled: false,
      ),

      // Rejected trip
      TripModel(
        id: '5',
        vesselId: vesselId,
        vesselName: 'Tàu Cá BĐ-00123',
        captainName: 'Nguyễn Văn A',
        status: 'REJECTED',
        requestedAt: now.subtract(const Duration(days: 15)),
        plannedDepartureDate: now.subtract(const Duration(days: 14)),
        plannedReturnDate: now.subtract(const Duration(days: 4)),
        departurePort: 'Cảng Quy Nhơn',
        fishingArea: 'Vùng biển Nam Trung Bộ',
        crewMemberIds: ['crew1'],
        crewCount: 5,
        rejectionReason: 'Giấy phép an toàn kỹ thuật đã hết hạn',
        logbookEnabled: false,
      ),
    ];
  }

  /// Create mock trip request
  Future<TripModel> createMockTripRequest(TripModel trip) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    return TripModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      vesselId: trip.vesselId,
      vesselName: trip.vesselName,
      captainName: trip.captainName,
      status: 'PENDING',
      requestedAt: DateTime.now(),
      plannedDepartureDate: trip.plannedDepartureDate,
      plannedReturnDate: trip.plannedReturnDate,
      departurePort: trip.departurePort,
      fishingArea: trip.fishingArea,
      crewMemberIds: trip.crewMemberIds,
      crewCount: trip.crewCount,
      logbookEnabled: false,
    );
  }

  /// Mock start trip
  Future<TripModel> startMockTrip(String tripId, TripModel currentTrip) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    return TripModel(
      id: currentTrip.id,
      vesselId: currentTrip.vesselId,
      vesselName: currentTrip.vesselName,
      captainName: currentTrip.captainName,
      status: 'IN_PROGRESS',
      requestedAt: currentTrip.requestedAt,
      approvedAt: currentTrip.approvedAt,
      plannedDepartureDate: currentTrip.plannedDepartureDate,
      plannedReturnDate: currentTrip.plannedReturnDate,
      actualDepartureDate: DateTime.now(),
      departurePort: currentTrip.departurePort,
      fishingArea: currentTrip.fishingArea,
      crewMemberIds: currentTrip.crewMemberIds,
      crewCount: currentTrip.crewCount,
      tripPermitId: currentTrip.tripPermitId,
      logbookEnabled: true, // Enable logbook
    );
  }

  /// Mock complete trip

  Future<TripModel> completeMockTrip(String tripId, TripModel currentTrip) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    return TripModel(
      id: currentTrip.id,
      vesselId: currentTrip.vesselId,
      vesselName: currentTrip.vesselName,
      captainName: currentTrip.captainName,
      status: 'COMPLETED',
      requestedAt: currentTrip.requestedAt,
      approvedAt: currentTrip.approvedAt,
      plannedDepartureDate: currentTrip.plannedDepartureDate,
      plannedReturnDate: currentTrip.plannedReturnDate,
      actualDepartureDate: currentTrip.actualDepartureDate,
      actualReturnDate: DateTime.now(),
      departurePort: currentTrip.departurePort,
      fishingArea: currentTrip.fishingArea,
      crewMemberIds: currentTrip.crewMemberIds,
      crewCount: currentTrip.crewCount,
      tripPermitId: currentTrip.tripPermitId,
      logbookEnabled: false, // Lock logbook
    );
  }
}
