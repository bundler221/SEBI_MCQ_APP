import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import '../../core/utils/logger.dart';
import '../../domain/entities/user.dart';
import '../../domain/repos/user_repository.dart';
import '../../services/auth/auth_service.dart';
import '../../data/models/user_model.dart';
import '../../services/ads/max_ad_service.dart';  // ✅ Changed from ad_service

class AuthState {
  final User? user;
  final bool isLoading;
  final String? error;
  final bool isAuthenticated;
  
  const AuthState({
    this.user,
    this.isLoading = false,
    this.error,
    this.isAuthenticated = false,
  });
  
  bool get isGuest => user?.isGuest ?? true;
  
  AuthState copyWith({
    User? user,
    bool? isLoading,
    String? error,
    bool? isAuthenticated,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }
}

class AuthViewModel extends StateNotifier<AuthState> {
  final AuthService authService;
  final UserRepository userRepository;
  
  AuthViewModel({
    required this.authService,
    required this.userRepository,
  }) : super(const AuthState()) {
    _init();
  }
  
  void _init() {
    authService.authStateChanges.listen((firebaseUser) {
      _handleAuthStateChange(firebaseUser);
    });
  }
  
  Future<void> _handleAuthStateChange(auth.User? firebaseUser) async {
    if (firebaseUser == null) {
      if (!state.isLoading) {
        final guestUser = UserModel.guest();
        await userRepository.updateUser(guestUser);
        
        // ✅ Disable premium for guest (MaxAdService)
        MaxAdService.instance.setPremium(false);
        
        state = state.copyWith(
          user: guestUser,
          isAuthenticated: false,
        );
        Logger.info('Switched to guest mode');
      }
    } else {
      try {
        final user = UserModel(
          uid: firebaseUser.uid,
          displayName: firebaseUser.displayName,
          email: firebaseUser.email,
          photoUrl: firebaseUser.photoURL,
          isPremium: false, // Default, will be updated from Firestore
          aiUsedToday: 0,
          weakTopics: {},
          quizzesTaken: 0,
        );
        
        await userRepository.updateUser(user);
        
        try {
          await userRepository.createUserIfNotExists(user);
          
          // ✅ Fetch user from Firestore to get premium status
          final firestoreUser = await userRepository.getCurrentUser();
          
          // ✅ Update MaxAdService with premium status
          MaxAdService.instance.setPremium(firestoreUser.isPremium);
          
          state = state.copyWith(
            user: firestoreUser,
            isAuthenticated: true,
            isLoading: false,
          );
          
          Logger.info('User authenticated: ${user.uid}, Premium: ${firestoreUser.isPremium}');
        } catch (e) {
          Logger.warning('Failed to sync to Firestore, continuing with local', error: e);
          
          state = state.copyWith(
            user: user,
            isAuthenticated: true,
            isLoading: false,
          );
        }
      } catch (e) {
        Logger.error('Failed to handle auth state', error: e);
        state = state.copyWith(
          isLoading: false,
          error: 'Authentication failed',
        );
      }
    }
  }
  
  Future<void> signInWithGoogle() async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final result = await authService.signInWithGoogle();
      if (!result.success) {
        state = state.copyWith(
          isLoading: false,
          error: result.message ?? 'Sign in failed',
        );
        return;
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Sign in failed: $e',
      );
      Logger.error('Google sign in failed', error: e);
    }
  }
  
  Future<void> signOut() async {
    try {
      await authService.signOut();
      
      // ✅ Disable premium on logout (MaxAdService)
      MaxAdService.instance.setPremium(false);
    } catch (e) {
      Logger.error('Sign out failed', error: e);
    }
  }
  
  void continueAsGuest() {
    state = state.copyWith(user: UserModel.guest());
  }
}
