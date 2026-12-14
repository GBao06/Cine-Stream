import 'package:cinestream/data/api/auth_client.dart';
import 'package:cinestream/data/models/user_model.dart';
import 'package:dio/dio.dart';

/// Authentication using https://dummyjson.com (no Firebase).
///
/// Test accounts: username `emilys` / password `emilyspass`
/// (see https://dummyjson.com/users for more).
class AuthServises {
  /// Access token lifetime requested from DummyJSON.
  static const int tokenLifetimeMinutes = 60;

  final AuthClient _authClient = AuthClient();

  Future<UserModel?> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _authClient.postData(
        '/auth/login',
        body: {
          'username': username.trim(),
          'password': password,
          'expiresInMins': tokenLifetimeMinutes,
        },
      );

      if (response.statusCode == 200 && response.data is Map) {
        return UserModel.fromJson(Map<String, dynamic>.from(response.data));
      }
      throw 'Login failed. Please try again.';
    } on DioException catch (e) {
      final data = e.response?.data;
      final serverMessage = data is Map ? data['message']?.toString() : null;
      if (e.response?.statusCode == 400) {
        throw serverMessage ?? 'Invalid username or password.';
      }
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout) {
        throw 'No internet connection. Please try again.';
      }
      throw 'Login failed: ${serverMessage ?? e.message ?? 'Unknown error'}';
    } catch (e) {
      throw e.toString();
    }
  }

  /// Gets a new access token using the refresh token.
  /// Returns the updated user, or `null` if the server rejected the refresh
  /// token (session really expired). Throws on network errors so the caller
  /// can keep the user logged in while offline.
  Future<UserModel?> refreshSession(UserModel user) async {
    if (user.refreshToken.isEmpty) return null;
    try {
      final response = await _authClient.postData(
        '/auth/refresh',
        body: {
          'refreshToken': user.refreshToken,
          'expiresInMins': tokenLifetimeMinutes,
        },
      );
      if (response.statusCode == 200 && response.data is Map) {
        final data = Map<String, dynamic>.from(response.data);
        user.accessToken = data['accessToken']?.toString() ?? user.accessToken;
        user.refreshToken =
            data['refreshToken']?.toString() ?? user.refreshToken;
        return user;
      }
      return null;
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (code == 400 || code == 401 || code == 403) return null;
      rethrow; // network problem: not a reason to log the user out
    }
  }

  /// DummyJSON does not persist new users: `/users/add` only simulates
  /// creating one. So registration here is a demo and the new account
  /// can NOT be used to log in afterwards.
  Future<UserModel?> signup({
    required String emailAddress,
    required String password,
    required String fullName,
  }) async {
    try {
      final response = await _authClient.postData(
        '/users/add',
        body: {
          'firstName': fullName.trim(),
          'lastName': '',
          'email': emailAddress.trim(),
          'username': emailAddress.trim().split('@').first,
          'password': password,
        },
      );

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          response.data is Map) {
        return UserModel.fromJson(Map<String, dynamic>.from(response.data));
      }
      throw 'Registration failed. Please try again.';
    } on DioException catch (e) {
      throw 'Registration failed: ${e.message ?? 'Unknown error'}';
    } catch (e) {
      throw e.toString();
    }
  }

  Future<void> signOut() async {
    // Nothing to do on the server; local data is cleared by UserProvider.
  }
}