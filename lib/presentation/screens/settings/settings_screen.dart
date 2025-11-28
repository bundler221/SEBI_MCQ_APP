import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../providers.dart';
import '../../../data/models/attempt_model.dart';
import '../../../data/models/user_model.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({Key? key}) : super(key: key);
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authViewModelProvider);
    final user = authState.user;

    // ✅ Get fresh data on every build
  final attemptsBox = Hive.box<AttemptModel>('attempts_box');
  final pendingAttempts = attemptsBox.values
      .where((a) => a.status == 'pending')
      .length;
    
    return Scaffold(
      appBar: AppBar(
      title: const Text('Settings'),
      actions: [
        // ✅ Add refresh button
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: () {
            // Force rebuild
            (context as Element).markNeedsBuild();
          },
        ),
      ],
    ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildAccountSection(context, ref, user),
          const SizedBox(height: 24),
          _buildSyncSection(context, ref),
          const SizedBox(height: 24),
          _buildDataSection(context, ref),
          const SizedBox(height: 24),
          _buildAboutSection(context),
        ],
      ),
    );
  }
  
  Widget _buildAccountSection(BuildContext context, WidgetRef ref, dynamic user) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Account',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            if (user != null) ...[
              ListTile(
                leading: CircleAvatar(
                  backgroundImage: user.photoUrl != null
                      ? NetworkImage(user.photoUrl!)
                      : null,
                  child: user.photoUrl == null
                      ? Icon(user.isGuest ? Icons.person_outline : Icons.person)
                      : null,
                ),
                title: Text(user.isGuest ? 'Guest User' : (user.displayName ?? 'User')),
                subtitle: Text(user.email ?? 'Not signed in'),
              ),
              const Divider(),
              ListTile(
                leading: Icon(
                  user.isPremium ? Icons.workspace_premium : Icons.star_border,
                  color: user.isPremium ? Colors.amber : null,
                ),
                title: Text(user.isPremium ? 'Premium Account' : 'Free Account'),
                trailing: !user.isPremium
                    ? TextButton(
                        onPressed: () {
                          // TODO: Navigate to upgrade screen
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Upgrade coming soon!')),
                          );
                        },
                        child: const Text('Upgrade'),
                      )
                    : null,
              ),
              ListTile(
                leading: const Icon(Icons.quiz),
                title: const Text('Quizzes Taken'),
                trailing: Text('${user.quizzesTaken}'),
              ),
            ],
          ],
        ),
      ),
    );
  }
  
  Widget _buildSyncSection(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authViewModelProvider);
    
    // Get sync status from Hive boxes
    final attemptsBox = Hive.box<AttemptModel>('attempts_box');
    final pendingAttempts = attemptsBox.values
        .where((a) => a.status == 'pending')
        .length;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sync & Data',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: Icon(
                authState.isAuthenticated ? Icons.cloud_done : Icons.cloud_off,
                color: authState.isAuthenticated ? Colors.green : Colors.grey,
              ),
              title: Text(authState.isAuthenticated ? 'Sync Enabled' : 'Sync Disabled'),
              subtitle: Text(
                authState.isAuthenticated
                    ? 'Data is being synced to cloud'
                    : 'Sign in to enable cloud sync',
              ),
            ),
            if (pendingAttempts > 0) ...[
  const Divider(),
  ListTile(
    leading: const Icon(Icons.pending_actions, color: Colors.orange),
    title: const Text('Pending Sync'),
    subtitle: Text('$pendingAttempts quiz attempts waiting to sync'),
    trailing: authState.isAuthenticated
        ? IconButton(
            icon: const Icon(Icons.sync),
            onPressed: () async {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Syncing...')),
              );
              
              try {
                // ✅ Trigger actual sync
                final attemptRepo = ref.read(attemptRepositoryProvider);
                await attemptRepo.syncPendingAttempts();
                
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('✅ Sync complete!'),
                    backgroundColor: Colors.green,
                  ),
                );
                
                // ✅ Force rebuild to update pending count
                ref.invalidate(attemptRepositoryProvider);
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('❌ Sync failed: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
          )
        : null,
  ),
],
          ],
        ),
      ),
    );
  }
  
  Widget _buildDataSection(BuildContext context, WidgetRef ref) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Data Management',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.download),
              title: const Text('Export Data'),
              subtitle: const Text('Download your quiz history'),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Export feature coming soon!')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_forever, color: Colors.red),
              title: const Text('Clear Local Data'),
              subtitle: const Text('Delete all cached questions and attempts'),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Clear Local Data?'),
                    content: const Text(
                      'This will delete all locally stored quiz data. '
                      'Cloud-synced data will not be affected.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () async {
                          await Hive.box<AttemptModel>('attempts_box').clear();
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Local data cleared')),
                          );
                        },
                        child: const Text('Clear', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildAboutSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'About',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            const ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('Version'),
              subtitle: Text('1.0.0'),
            ),
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: const Text('Privacy Policy'),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Privacy policy coming soon!')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: const Text('Terms of Service'),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Terms coming soon!')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}


