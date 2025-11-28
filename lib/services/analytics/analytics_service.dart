import 'package:firebase_analytics/firebase_analytics.dart';
import '../../core/utils/logger.dart';

class AdsAnalytics {
  static final AdsAnalytics _instance = AdsAnalytics._internal();
  static AdsAnalytics get instance => _instance;
  
  AdsAnalytics._internal();
  
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  
  // Banner Events
  Future<void> logBannerImpression() async {
    try {
      await _analytics.logEvent(
        name: 'max_banner_impression',
        parameters: {
          'ad_type': 'banner',
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
      Logger.info('Analytics: max_banner_impression');
    } catch (e) {
      Logger.error('Failed to log banner impression', error: e);
    }
  }
  
  // Interstitial Events
  Future<void> logInterstitialDisplayed() async {
    try {
      await _analytics.logEvent(
        name: 'max_interstitial_displayed',
        parameters: {
          'ad_type': 'interstitial',
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
      Logger.info('Analytics: max_interstitial_displayed');
    } catch (e) {
      Logger.error('Failed to log interstitial displayed', error: e);
    }
  }
  
  Future<void> logInterstitialClicked() async {
    try {
      await _analytics.logEvent(
        name: 'max_interstitial_clicked',
        parameters: {
          'ad_type': 'interstitial',
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
      Logger.info('Analytics: max_interstitial_clicked');
    } catch (e) {
      Logger.error('Failed to log interstitial clicked', error: e);
    }
  }
  
  // Rewarded Events
  Future<void> logRewardedDisplayed() async {
    try {
      await _analytics.logEvent(
        name: 'max_rewarded_displayed',
        parameters: {
          'ad_type': 'rewarded',
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
      Logger.info('Analytics: max_rewarded_displayed');
    } catch (e) {
      Logger.error('Failed to log rewarded displayed', error: e);
    }
  }
  
  Future<void> logRewardedCompleted() async {
    try {
      await _analytics.logEvent(
        name: 'max_rewarded_completed',
        parameters: {
          'ad_type': 'rewarded',
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
      Logger.info('Analytics: max_rewarded_completed');
    } catch (e) {
      Logger.error('Failed to log rewarded completed', error: e);
    }
  }
  
  Future<void> logRewardedRewardGranted({
    required String amount,
    required String type,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'max_rewarded_reward_granted',
        parameters: {
          'ad_type': 'rewarded',
          'reward_amount': amount,
          'reward_type': type,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
      Logger.info('Analytics: max_rewarded_reward_granted');
    } catch (e) {
      Logger.error('Failed to log rewarded reward granted', error: e);
    }
  }
}
