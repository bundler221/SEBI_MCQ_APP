import 'package:flutter/material.dart';
import '../../../services/ads/max_ad_service.dart';  // ✅ Changed from ad_service
import '../../../core/utils/logger.dart';

class ExplanationDialog {
  static Future<void> show(
    BuildContext context, {
    required String explanation,
    required bool isPremium,
  }) async {
    if (isPremium) {
      // Premium users see explanation immediately
      _showExplanationDialog(context, explanation);
      return;
    }
    
    // Free users watch rewarded ad
    final adService = MaxAdService.instance;  // ✅ Changed from AdService
    
    final shouldShow = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.lock, color: Colors.orange),
            SizedBox(width: 8),
            Text('Unlock Explanation'),
          ],
        ),
        content: const Text(
          'Watch a short video to unlock the explanation for this question.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(context, true),
            icon: const Icon(Icons.play_circle_outline),
            label: const Text('Watch Ad'),
          ),
        ],
      ),
    );
    
    if (shouldShow != true) return;
    
    // Show loading
    if (!context.mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );
    
    // ✅ Show MAX rewarded ad
    final success = await adService.showRewarded(
      onRewarded: () {
        Logger.info('User earned reward - unlocking explanation');
      },
    );
    
    // Close loading
    if (!context.mounted) return;
    Navigator.pop(context);
    
    if (success) {
      _showExplanationDialog(context, explanation);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ad not available. Please try again later.'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }
  
  static void _showExplanationDialog(BuildContext context, String explanation) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.lightbulb, color: Colors.amber),
            SizedBox(width: 8),
            Text('Explanation'),
          ],
        ),
        content: SingleChildScrollView(
          child: Text(explanation),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it!'),
          ),
        ],
      ),
    );
  }
}
