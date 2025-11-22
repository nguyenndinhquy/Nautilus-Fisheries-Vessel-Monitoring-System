import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/crew_member_model.dart';

class CrewRepository {
  final String baseUrl;
  final http.Client client;

  CrewRepository({
    required this.baseUrl,
    http.Client? client,
  }) : client = client ?? http.Client();

  /// Get all crew members for a vessel
  Future<List<CrewMemberModel>> getCrewMembers(String vesselId) async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/api/vessels/$vesselId/crew'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> crewList = data['data'] ?? data;
        return crewList.map((json) => CrewMemberModel.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load crew members: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching crew members: $e');
    }
  }

  /// Add a new crew member
  Future<CrewMemberModel> addCrewMember(
    String vesselId,
    CrewMemberModel member,
  ) async {
    try {
      final response = await client.post(
        Uri.parse('$baseUrl/api/vessels/$vesselId/crew'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(member.toJsonForCreate()),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        return CrewMemberModel.fromJson(data['data'] ?? data);
      } else {
        throw Exception('Failed to add crew member: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error adding crew member: $e');
    }
  }

  /// Remove a crew member
  Future<void> removeCrewMember(String vesselId, String memberId) async {
    try {
      final response = await client.delete(
        Uri.parse('$baseUrl/api/vessels/$vesselId/crew/$memberId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to remove crew member: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error removing crew member: $e');
    }
  }

  /// Get mock crew members for testing
  Future<List<CrewMemberModel>> getMockCrewMembers(String vesselId) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));
    
    return [
      CrewMemberModel(
        id: '1',
        name: 'Trần Văn B',
        position: 'Thuyền trưởng',
        phone: '090-123-4567',
      ),
      CrewMemberModel(
        id: '2',
        name: 'Lê Thị C',
        position: 'Thuyền phó',
        phone: '091-234-5678',
      ),
      CrewMemberModel(
        id: '3',
        name: 'Phạm Văn D',
        position: 'Thủy thủ',
        phone: '092-345-6789',
      ),
      CrewMemberModel(
        id: '4',
        name: 'Nguyễn Thị E',
        position: 'Thủy thủ',
        phone: '093-456-7890',
      ),
    ];
  }

  /// Mock add crew member for testing
  Future<CrewMemberModel> mockAddCrewMember(
    String vesselId,
    CrewMemberModel member,
  ) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));
    
    // Return the member with a generated ID
    return CrewMemberModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: member.name,
      position: member.position,
      phone: member.phone,
      email: member.email,
      emergencyContact: member.emergencyContact,
    );
  }
}
