import 'package:quanlytauca/features/auth/data/models/user_model.dart';

/// Repository interface for account operations
abstract class AccountRepository {
  /// Get current user profile
  Future<UserModel> getProfile();

  /// Update user profile
  Future<UserModel> updateProfile({
    String? username,
    String? email,
    String? phone,
  });

  /// Change password
  /// Note: After successful password change, refresh token is invalidated
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}
