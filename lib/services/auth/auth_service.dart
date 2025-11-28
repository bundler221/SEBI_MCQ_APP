import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../core/utils/logger.dart';
import '../../core/errors/exceptions.dart';
import '../../domain/entities/user.dart' as domain;
import '../../data/models/user_model.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  
  final auth.FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;
  
  AuthService._internal()
      : _firebaseAuth = auth.FirebaseAuth.instance,
        _googleSignIn = GoogleSignIn(
          scopes: ['email', 'profile'],
          // Add clientId for web
          clientId: kIsWeb 
              ? '1069168551778-bkddd28lfof4mdjnmrg1cgfanco4kapt.apps.googleusercontent.com'
              : null,
        );
  
  Stream<auth.User?> get authStateChanges => _firebaseAuth.authStateChanges();
  
  auth.User? get currentFirebaseUser => _firebaseAuth.currentUser;
  
  bool get isAuthenticated => currentFirebaseUser != null;
  
  bool get isGuest => !isAuthenticated;
  
  String? get currentUserId => currentFirebaseUser?.uid;
  
  Future<AuthResult> signInWithGoogle() async {
    try {
      Logger.info('Starting Google Sign-In...');
      
      // Trigger Google Sign-In flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      
      if (googleUser == null) {
        Logger.warning('Google Sign-In cancelled by user');
        return AuthResult(
          success: false,
          message: 'Sign-in cancelled',
        );
      }
      
      // Obtain auth details
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      
      // Create Firebase credential
      final credential = auth.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      
      // Sign in to Firebase
      final auth.UserCredential userCredential = 
          await _firebaseAuth.signInWithCredential(credential);
      
      final user = userCredential.user;
      
      if (user == null) {
        throw AuthException('Authentication failed - no user returned');
      }
      
      Logger.info('Google Sign-In successful: ${user.uid}');
      
      return AuthResult(
        success: true,
        message: 'Sign-in successful',
        user: _mapFirebaseUserToDomain(user),
      );
    } on auth.FirebaseAuthException catch (e) {
      Logger.error('Firebase Auth error', error: e);
      return AuthResult(
        success: false,
        message: _getAuthErrorMessage(e),
      );
    } catch (e, stackTrace) {
      Logger.error('Sign-in error', error: e, stackTrace: stackTrace);
      return AuthResult(
        success: false,
        message: 'Sign-in failed: ${e.toString()}',
      );
    }
  }
  
  Future<void> signOut() async {
    try {
      await Future.wait([
        _firebaseAuth.signOut(),
        _googleSignIn.signOut(),
      ]);
      Logger.info('User signed out successfully');
    } catch (e) {
      Logger.error('Sign-out error', error: e);
      throw AuthException('Sign-out failed: ${e.toString()}');
    }
  }
  
  domain.User? mapCurrentUserToDomain() {
    final firebaseUser = currentFirebaseUser;
    if (firebaseUser == null) return null;
    return _mapFirebaseUserToDomain(firebaseUser);
  }
  
  domain.User _mapFirebaseUserToDomain(auth.User firebaseUser) {
    return UserModel(
      uid: firebaseUser.uid,
      displayName: firebaseUser.displayName,
      email: firebaseUser.email,
      photoUrl: firebaseUser.photoURL,
      isPremium: false,
      aiUsedToday: 0,
      weakTopics: {},
      quizzesTaken: 0,
    );
  }
  
  String _getAuthErrorMessage(auth.FirebaseAuthException e) {
    switch (e.code) {
      case 'account-exists-with-different-credential':
        return 'An account already exists with this email';
      case 'invalid-credential':
        return 'Invalid credentials provided';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled';
      case 'user-disabled':
        return 'This account has been disabled';
      case 'user-not-found':
        return 'No account found with this email';
      case 'wrong-password':
        return 'Incorrect password';
      case 'network-request-failed':
        return 'Network error. Please check your connection';
      default:
        return e.message ?? 'Authentication failed';
    }
  }
}

class AuthResult {
  final bool success;
  final String? message;
  final domain.User? user;
  
  AuthResult({
    required this.success,
    this.message,
    this.user,
  });
}

class AuthException implements Exception {
  final String message;
  AuthException(this.message);
  
  @override
  String toString() => 'AuthException: $message';
}
