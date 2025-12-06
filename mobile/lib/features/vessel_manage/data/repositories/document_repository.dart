import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:path/path.dart' as path;
import 'dart:convert';
import '../models/document_model.dart';

import 'package:quanlytauca/core/services/token_service.dart';

class DocumentRepository {
  final String baseUrl;
  final http.Client client;
  final TokenService? tokenService;

  DocumentRepository({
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

  /// Get all documents for a vessel
  Future<List<DocumentModel>> getDocuments(String vesselId) async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/api/vessels/$vesselId/documents'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> docList = data['data'] ?? data;
        return docList.map((json) => DocumentModel.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load documents: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching documents: $e');
    }
  }

  /// Add a new document with optional file attachment
  Future<DocumentModel> addDocument(
    String vesselId,
    DocumentModel document,
    File? file,
  ) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/api/vessels/$vesselId/documents'),
      );

      if (tokenService != null) {
        final token = await tokenService!.getAccessToken();
        if (token != null) {
          request.headers['Authorization'] = 'Bearer $token';
        }
      }

      // Add document metadata as fields - FIXED to match backend schema
      request.fields['documentName'] = document.name; // Changed from 'name'
      request.fields['documentType'] = document.type; // Changed from 'type'
      request.fields['expiryDate'] = document.expiryDate.toIso8601String(); // Changed from 'expiry_date'

      // Add file if provided
      if (file != null) {
        final fileName = path.basename(file.path);
        final extension = path.extension(file.path).toLowerCase();

        // Determine content type based on file extension
        MediaType contentType;
        if (extension == '.pdf') {
          contentType = MediaType('application', 'pdf');
        } else if (extension == '.jpg' || extension == '.jpeg') {
          contentType = MediaType('image', 'jpeg');
        } else if (extension == '.png') {
          contentType = MediaType('image', 'png');
        } else {
          contentType = MediaType('application', 'octet-stream');
        }

        request.files.add(
          await http.MultipartFile.fromPath(
            'file',
            file.path,
            filename: fileName,
            contentType: contentType,
          ),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        return DocumentModel.fromJson(data['data'] ?? data);
      } else {
        throw Exception('Failed to add document: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error adding document: $e');
    }
  }

  /// Get mock documents for testing
  Future<List<DocumentModel>> getMockDocuments(String vesselId) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    return [
      DocumentModel(
        id: '1',
        name: 'Giấy chứng nhận đăng ký tàu cá',
        type: 'Giấy phép',
        expiryDate: DateTime(2026, 12, 31),
        status: 'approved',
      ),
      DocumentModel(
        id: '2',
        name: 'Giấy phép khai thác thủy sản',
        type: 'Giấy phép',
        expiryDate: DateTime(2025, 6, 15),
        status: 'approved',
      ),
      DocumentModel(
        id: '3',
        name: 'Bảo hiểm tàu',
        type: 'Bảo hiểm',
        expiryDate: DateTime(2024, 11, 20),
        status: 'approved',
      ),
      DocumentModel(
        id: '4',
        name: 'Giấy chứng nhận an toàn kỹ thuật',
        type: 'Kiểm định',
        expiryDate: DateTime(2025, 8, 1),
        status: 'pending',
        submittedAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ];
  }

  /// Mock add document (for testing without backend)
  Future<DocumentModel> addMockDocument(
    String vesselId,
    DocumentModel document,
    File? file,
  ) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    // Create document with pending status
    return DocumentModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: document.name,
      type: document.type,
      expiryDate: document.expiryDate,
      status: 'pending',
      fileUrl: file != null
          ? 'mock://uploaded/${path.basename(file.path)}'
          : null,
      fileType: file != null
          ? (path.extension(file.path).toLowerCase() == '.pdf'
                ? 'pdf'
                : 'image')
          : null,
      submittedAt: DateTime.now(),
    );
  }
}
