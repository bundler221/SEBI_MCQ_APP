import 'package:flutter/material.dart';
import 'package:applovin_max/applovin_max.dart';
import '../../services/ads/max_ad_service.dart';
import '../../core/utils/logger.dart';

class MAXBannerAdWidget extends StatefulWidget {
  const MAXBannerAdWidget({Key? key}) : super(key: key);

  @override
  State<MAXBannerAdWidget> createState() => _MAXBannerAdWidgetState();
}

class _MAXBannerAdWidgetState extends State<MAXBannerAdWidget> {
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadBannerAd();
  }

  void _loadBannerAd() {
    final adService = MaxAdService.instance;

    // Don't load if premium or not initialized
    if (adService.isPremium || !adService.isInitialized) {
      return;
    }

    // Setup banner listener
    AppLovinMAX.setBannerListener(AdViewAdListener(
      onAdLoadedCallback: (adUnitId) {
        if (mounted) {
          setState(() => _isLoaded = true);
        }
        Logger.info('Banner ad loaded: $adUnitId');
      },
      onAdLoadFailedCallback: (adUnitId, error) {
        Logger.error('Banner ad failed to load: $adUnitId', error: error);
        if (mounted) {
          setState(() => _isLoaded = false);
        }
      },
      onAdClickedCallback: (adUnitId) {
        Logger.info('Banner ad clicked: $adUnitId');
      },
      onAdExpandedCallback: (adUnitId) {
        Logger.info('Banner ad expanded: $adUnitId');
      },
      onAdCollapsedCallback: (adUnitId) {
        Logger.info('Banner ad collapsed: $adUnitId');
      },
    ));

    // Create banner ad
    AppLovinMAX.createBanner(
      adService.bannerAdUnitId,
      AdViewPosition.bottomCenter,
    );

    // Show banner
    AppLovinMAX.showBanner(adService.bannerAdUnitId);
  }

  @override
  void dispose() {
    final adService = MaxAdService.instance;
    if (!adService.isPremium && adService.isInitialized) {
      // Hide and destroy banner
      AppLovinMAX.hideBanner(adService.bannerAdUnitId);
      AppLovinMAX.destroyBanner(adService.bannerAdUnitId);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Hide if premium
    if (MaxAdService.instance.isPremium) {
      return const SizedBox.shrink();
    }

    // Hide if not loaded
    if (!_isLoaded || !MaxAdService.instance.isInitialized) {
      return const SizedBox.shrink();
    }

    // Reserve space for banner ad (AppLovin handles the actual rendering)
    return SafeArea(
      child: Container(
        alignment: Alignment.center,
        width: double.infinity,
        height: 50, // Standard banner height
        color: Colors.transparent,
      ),
    );
  }
}
