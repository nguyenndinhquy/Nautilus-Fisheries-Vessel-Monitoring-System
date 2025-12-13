import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:quanlytauca/core/services/token_service.dart';

class TokenDebugScreen extends StatefulWidget {
  const TokenDebugScreen({super.key});

  @override
  State<TokenDebugScreen> createState() => _TokenDebugScreenState();
}

class _TokenDebugScreenState extends State<TokenDebugScreen> {
  String? _token;
  bool _loading = false;

  Future<void> _checkToken() async {
    setState(() => _loading = true);
    try {
      final tokenService = TokenService(const FlutterSecureStorage());
      final token = await tokenService.getToken();
      setState(() {
        _token = token;
        _loading = false;
      });
      print('Token retrieved: ${token?.substring(0, 20)}...');
    } catch (e) {
      setState(() {
        _token = 'Error: $e';
        _loading = false;
      });
      print('Error getting token: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _checkToken();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Token Debug'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Current Token:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (_loading)
              const CircularProgressIndicator()
            else if (_token == null)
              const Text(
                'No token found (not logged in)',
                style: TextStyle(color: Colors.red),
              )
            else
              SelectableText(
                _token!,
                style: const TextStyle(fontSize: 12),
              ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _checkToken,
              child: const Text('Refresh Token'),
            ),
          ],
        ),
      ),
    );
  }
}
