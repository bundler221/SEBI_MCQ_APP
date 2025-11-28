import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:applovin_max/applovin_max.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/utils/logger.dart';

class MaxAdService {
  static final MaxAdService _instance = MaxAdService._internal();
  static MaxAdService get instance => _instance;
  
  MaxAdService._internal();
  
  // ⚠️ REPLACE WITH YOUR REAL AD UNIT IDs from AppLovin Dashboard
  static const String _bannerAdUnitIdAndroid = 'YOUR_ANDROID_BANNER_AD_UNIT_ID';
  static const String _bannerAdUnitIdiOS = 'YOUR_IOS_BANNER_AD_UNIT_ID';
  static const String _interstitialAdUnitIdAndroid = 'YOUR_ANDROID_INTERSTITIAL_AD_UNIT_ID';
  static const String _interstitialAdUnitIdiOS = 'YOUR_IOS_INTERSTITIAL_AD_UNIT_ID';
  static const String _rewardedAdUnitIdAndroid = 'YOUR_ANDROID_REWARDED_AD_UNIT_ID';
  static const String _rewardedAdUnitIdiOS = 'YOUR_IOS_REWARDED_AD_UNIT_ID';
  
  // State
  bool _isPremium = false;
  bool _isInitialized = false;
  bool _isInterstitialReady = false;
  bool _isRewardedReady = false;
  
  // Frequency control
  static const int _interstitialFrequency = 3; // Show every 3 quizzes
  static const String _quizCountKey = 'quiz_completion_count';
  
  // Getters
  bool get isPremium => _isPremium;
  bool get isInitialized => _isInitialized;
  bool get isInterstitialReady => _isInterstitialReady;
  bool get isRewardedReady => _isRewardedReady;
  
  String get bannerAdUnitId {
    if (kIsWeb) return '';
    if (Platform.isAndroid) return _bannerAdUnitIdAndroid;
    if (Platform.isIOS) return _bannerAdUnitIdiOS;
    return '';
  }
  
  String get interstitialAdUnitId {
    if (kIsWeb) return '';
    if (Platform.isAndroid) return _interstitialAdUnitIdAndroid;
    if (Platform.isIOS) return _interstitialAdUnitIdiOS;
    return '';
  }
  
  String get rewardedAdUnitId {
    if (kIsWeb) return '';
    if (Platform.isAndroid) return _rewardedAdUnitIdAndroid;
    if (Platform.isIOS) return _rewardedAdUnitIdiOS;
    return '';
  }
  
  /// Initialize AppLovin MAX SDK
  Future<void> init() async {
    if (_isInitialized) {
      Logger.info('MaxAdService already initialized');
      return;
    }
    
    if (kIsWeb) {
      Logger.info('Ads not supported on web');
      _isInitialized = true;
      return;
    }
    
    try {
      // ⚠️ REPLACE 'YOUR_SDK_KEY_HERE' with your actual SDK key
      await AppLovinMAX.initialize('YOUR_SDK_KEY_HERE');
      
      // Set user consent (if applicable - GDPR/CCPA)
      // AppLovinMAX.setHasUserConsent(true);
      // AppLovinMAX.setIsAgeRestrictedUser(false);
      
      // Enable verbose logging in debug mode
      if (kDebugMode) {
        AppLovinMAX.setVerboseLogging(true);
      }
      
      _isInitialized = true;
      Logger.info('AppLovin MAX initialized successfully');
      
      // Setup ad listeners
      _setupInterstitialListeners();
      _setupRewardedListeners();
      
      // Pre-load ads
      _loadInterstitialAd();
      _loadRewardedAd();
      
    } catch (e, stackTrace) {
      Logger.error('Failed to initialize AppLovin MAX', error: e, stackTrace: stackTrace);
      _isInitialized = false;
    }
  }
  
  /// Set premium status (disables all ads)
  void setPremium(bool isPremium) {
    _isPremium = isPremium;
    
    if (_isPremium) {
      Logger.info('Premium activated - ads disabled');
    } else {
      Logger.info('Premium deactivated - ads enabled');
      // Pre-load ads when premium is turned off
      _loadInterstitialAd();
      _loadRewardedAd();
    }
  }
  
  /// Setup interstitial ad listeners
  void _setupInterstitialListeners() {
    AppLovinMAX.setInterstitialListener(InterstitialListener(
      onAdLoadedCallback: (adUnitId) {
        _isInterstitialReady = true;
        Logger.info('Interstitial ad loaded: $adUnitId');
      },
      onAdLoadFailedCallback: (adUnitId, error) {
        _isInterstitialReady = false;
        Logger.error('Interstitial ad failed to load: $adUnitId', error: error);
        
        // Retry loading after 30 seconds
        Future.delayed(const Duration(seconds: 30), () {
          if (!_isPremium && _isInitialized) {
            _loadInterstitialAd();
          }
        });
      },
      onAdDisplayedCallback: (adUnitId) {
        Logger.info('Interstitial ad displayed: $adUnitId');
      },
      onAdDisplayFailedCallback: (adUnitId, error) {
        _isInterstitialReady = false;
        Logger.error('Interstitial ad failed to display: $adUnitId', error: error);
        _loadInterstitialAd(); // Load next ad
      },
      onAdClickedCallback: (adUnitId) {
        Logger.info('Interstitial ad clicked: $adUnitId');
      },
      onAdHiddenCallback: (adUnitId) {
        _isInterstitialReady = false;
        Logger.info('Interstitial ad hidden: $adUnitId');
        _loadInterstitialAd(); // Pre-load next ad
      },
    ));
  }
  
  /// Setup rewarded ad listeners
  void _setupRewardedListeners() {
    AppLovinMAX.setRewardedAdListener(RewardedAdListener(
      onAdLoadedCallback: (adUnitId) {
        _isRewardedReady = true;
        Logger.info('Rewarded ad loaded: $adUnitId');
      },
      onAdLoadFailedCallback: (adUnitId, error) {
        _isRewardedReady = false;
        Logger.error('Rewarded ad failed to load: $adUnitId', error: error);
        
        // Retry loading after 30 seconds
        Future.delayed(const Duration(seconds: 30), () {
          if (!_isPremium && _isInitialized) {
            _loadRewardedAd();
          }
        });
      },
      onAdDisplayedCallback: (adUnitId) {
        Logger.info('Rewarded ad displayed: $adUnitId');
      },
      onAdDisplayFailedCallback: (adUnitId, error) {
        _isRewardedReady = false;
        Logger.error('Rewarded ad failed to display: $adUnitId', error: error);
        _loadRewardedAd(); // Load next ad
      },
      onAdClickedCallback: (adUnitId) {
        Logger.info('Rewarded ad clicked: $adUnitId');
      },
      onAdHiddenCallback: (adUnitId) {
        _isRewardedReady = false;
        Logger.info('Rewarded ad hidden: $adUnitId');
        _loadRewardedAd(); // Pre-load next ad
      },
      onAdReceivedRewardCallback: (adUnitId, reward) {
        Logger.info('Rewarded ad reward received: $adUnitId - ${reward.amount} ${reward.label}');
        // Reward is handled in showRewarded() callback
      },
    ));
  }
  
  /// Load interstitial ad
  void _loadInterstitialAd() {
    if (_isPremium || !_isInitialized || kIsWeb) return;
    
    AppLovinMAX.loadInterstitial(interstitialAdUnitId);
  }
  
  /// Show interstitial ad based on frequency
  Future<void> showInterstitialIfReady() async {
    if (_isPremium || !_isInitialized || kIsWeb) {
      Logger.info('Interstitial skipped: premium=$_isPremium, initialized=$_isInitialized');
      return;
    }
    
    try {
      final prefs = await SharedPreferences.getInstance();
      int quizCount = prefs.getInt(_quizCountKey) ?? 0;
      quizCount++;
      
      await prefs.setInt(_quizCountKey, quizCount);
      Logger.info('Quiz completion count: $quizCount');
      
      // Show ad every N quizzes
      if (quizCount % _interstitialFrequency == 0) {
        final isReady = await AppLovinMAX.isInterstitialReady(interstitialAdUnitId) ?? false;
        
        if (isReady) {
          Logger.info('Showing interstitial ad');
          await AppLovinMAX.showInterstitial(interstitialAdUnitId);
        } else {
          Logger.warning('Interstitial ad not ready');
          _loadInterstitialAd(); // Try loading
        }
      } else {
        Logger.info('Interstitial ad skipped (frequency control)');
      }
    } catch (e) {
      Logger.error('Error in showInterstitialIfReady', error: e);
    }
  }
  
  /// Load rewarded ad
  void _loadRewardedAd() {
    if (_isPremium || !_isInitialized || kIsWeb) return;
    
    AppLovinMAX.loadRewardedAd(rewardedAdUnitId);
  }
  
  /// Show rewarded ad and execute callback on reward
  Future<bool> showRewarded({
    required Function() onRewarded,
    Function()? onAdDismissed,
  }) async {
    if (_isPremium) {
      Logger.info('Premium user - skipping rewarded ad');
      onRewarded();
      return true;
    }
    
    if (!_isInitialized || kIsWeb) {
      Logger.warning('Ads not available on this platform');
      return false;
    }
    
    try {
      final isReady = await AppLovinMAX.isRewardedAdReady(rewardedAdUnitId) ?? false;
      
      if (!isReady) {
        Logger.warning('Rewarded ad not ready - loading...');
        _loadRewardedAd();
        
        // Wait briefly for ad to load
        await Future.delayed(const Duration(seconds: 2));
        
        final isReadyNow = await AppLovinMAX.isRewardedAdReady(rewardedAdUnitId) ?? false;
        if (!isReadyNow) {
          Logger.warning('Rewarded ad still not available');
          return false;
        }
      }
      
      // Setup one-time reward callback
      bool rewardGranted = false;
      
      AppLovinMAX.setRewardedAdListener(RewardedAdListener(
        onAdReceivedRewardCallback: (adUnitId, reward) {
          if (!rewardGranted) {
            rewardGranted = true;
            Logger.info('User earned reward: ${reward.amount} ${reward.label}');
            onRewarded();
          }
        },
        onAdHiddenCallback: (adUnitId) {
          onAdDismissed?.call();
          _loadRewardedAd(); // Pre-load next ad
          
          // Restore default listener
          _setupRewardedListeners();
        },
        onAdLoadedCallback: (adUnitId) {},
        onAdLoadFailedCallback: (adUnitId, error) {},
        onAdDisplayedCallback: (adUnitId) {},
        onAdDisplayFailedCallback: (adUnitId, error) {
          _loadRewardedAd();
          _setupRewardedListeners();
        },
        onAdClickedCallback: (adUnitId) {},
      ));
      
      Logger.info('Showing rewarded ad');
      await AppLovinMAX.showRewardedAd(rewardedAdUnitId);
      
      return rewardGranted;
    } catch (e) {
      Logger.error('Error showing rewarded ad', error: e);
      return false;
    }
  }
  
  /// Dispose resources (cleanup)
  void dispose() {
    Logger.info('MaxAdService disposed');
  }
}
