import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:http_parser/http_parser.dart';
import 'package:path/path.dart' as path;
import '../models/crew_member_model.dart';

import 'package:quanlytauca/core/services/token_service.dart';

class CrewRepository {
  final String baseUrl;
  final http.Client client;
  final TokenService? tokenService;

  CrewRepository({
    required this.baseUrl,
    http.Client? client,
    this.tokenService,
  }) : client = client ?? http.Client();

  Future<Map<String, String>> _getHeaders() async {
    final headers = {'Content-Type': 'application/json'};
    if (tokenService != null) {
      final token = await tokenService!.getAccessToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  /// Get all crew members
  Future<List<CrewMemberModel>> getCrewMembers(String vesselId) async {
    try {
      // Backend uses /api/crew endpoint, not /api/vessels/:id/crew
      final response = await client.get(
        Uri.parse('$baseUrl/api/crew'),
        headers: await _getHeaders(),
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

  /// Upload a photo to the server
  Future<String> uploadPhoto(File photoFile) async {
    try {
      final uri = Uri.parse('$baseUrl/api/upload');
      final request = http.MultipartRequest('POST', uri);

      if (tokenService != null) {
        final token = await tokenService!.getAccessToken();
        if (token != null) {
          request.headers['Authorization'] = 'Bearer $token';
        }
      }

      // Get file extension and content type
      final extension = path.extension(photoFile.path).toLowerCase();
      MediaType contentType;

      if (extension == '.jpg' || extension == '.jpeg') {
        contentType = MediaType('image', 'jpeg');
      } else if (extension == '.png') {
        contentType = MediaType('image', 'png');
      } else {
        throw Exception('Unsupported file type. Only JPG and PNG are allowed.');
      }

      // Add the file to the request
      final multipartFile = await http.MultipartFile.fromPath(
        'file', // Field name expected by the backend
        photoFile.path,
        contentType: contentType,
      );
      request.files.add(multipartFile);

      // Send the request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        // API returns { url: "/uploads/uuid.jpg" }
        final photoUrl = data['url'];
        if (photoUrl == null) {
          throw Exception('No URL returned from upload');
        }
        return photoUrl;
      } else {
        throw Exception('Failed to upload photo: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error uploading photo: $e');
    }
  }

  /// Add a new crew member
  Future<CrewMemberModel> addCrewMember(
    String vesselId,
    CrewMemberModel member,
  ) async {
    try {
      final response = await client.post(
        Uri.parse('$baseUrl/api/crew'), // Changed from vessel-specific endpoint
        headers: await _getHeaders(),
        body: json.encode({
          ...member.toJsonForCreate(),
          'vessel_id': vesselId, // Include vesselId in the body
        }),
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
      photoUrl: member.photoUrl, // Include photoUrl
    );
  }
}
