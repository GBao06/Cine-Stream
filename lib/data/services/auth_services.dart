import 'package:cinestream/data/models/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Authentication using Firebase Authentication.
class AuthServises {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  UserModel _toUserModel(User user, {String? fallbackName}) {
    final email = user.email ?? '';
    final displayName = (user.displayName?.trim().isNotEmpty ?? false)
        ? user.displayName!.trim()
        : (fallbackName?.trim().isNotEmpty ?? false)
        ? fallbackName!.trim()
        : email.split('@').first;

    return UserModel(
      uid: user.uid,
      email: email,
      username: email.split('@').first,
      firstName: displayName,
      lastName: '',
      gender: '',
      image: user.photoURL ?? '',
    );
  }

  UserModel? getCurrentUser() {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _toUserModel(user);
  }

  Future<UserModel?> login({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw 'Login failed. Please try again.';
      }
      return _toUserModel(user);
    } on FirebaseAuthException catch (e) {
      throw _mapAuthError(e);
    } catch (e) {
      throw e.toString();
    }
  }

  Future<UserModel?> signup({
    required String emailAddress,
    required String password,
    required String fullName,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: emailAddress.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw 'Registration failed. Please try again.';
      }
      final trimmedName = fullName.trim();
      if (trimmedName.isNotEmpty) {
        await user.updateDisplayName(trimmedName);
        await user.reload();
      }
      return _toUserModel(
        _auth.currentUser ?? user,
        fallbackName: trimmedName,
      );
    } on FirebaseAuthException catch (e) {
      throw _mapAuthError(e);
    } catch (e) {
      throw e.toString();
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password is too weak (at least 6 characters).';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'No internet connection. Please try again.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }
}
