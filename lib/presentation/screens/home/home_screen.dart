import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';  // ✅ Add this
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/error_widget.dart';
import '../../../data/models/question_model.dart';  // ✅ Add this
import '../../providers.dart';


class HomeScreen extends ConsumerWidget {
  const HomeScreen({Key? key}) : super(key: key);
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeViewModelProvider);
    final authState = ref.watch(authViewModelProvider);
    
   return Scaffold(
  appBar: AppBar(
    title: const Text('SEBI Grade A IT'),
    actions: [
      IconButton(
        icon: const Icon(Icons.settings),
        onPressed: () => Navigator.pushNamed(context, '/settings'),
      ),
    ],
  ),
  body: homeState.isLoading
      ? const LoadingWidget(message: 'Loading subjects...')
      : homeState.error != null
          ? ErrorDisplayWidget(
              message: homeState.error!,
              onRetry: () => ref.read(homeViewModelProvider.notifier).refresh(),
            )
          : RefreshIndicator(
              onRefresh: () async => ref.read(homeViewModelProvider.notifier).refresh(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildUserCard(context, authState, ref),
                    const SizedBox(height: 24),
                    _buildQuickActions(context, authState),
                    const SizedBox(height: 24),
                    Text(
                      'Practice by Subject',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),
                    _buildSubjectGrid(context, homeState.subjects),
                  ],
                ),
              ),
            ),
  floatingActionButton: FloatingActionButton(  // ✅ Add debug button
    onPressed: () async {
      final box = Hive.box<QuestionModel>('questions_box');
      print('=== DEBUG INFO ===');
      print('Questions in box: ${box.length}');
      
      if (box.isNotEmpty) {
        final firstQuestion = box.values.first;
        print('First question subject: ${firstQuestion.tagsModel.subject}');
        print('First question topic: ${firstQuestion.tagsModel.topic}');
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Questions in Hive: ${box.length}')),
      );
    },
    child: const Icon(Icons.bug_report),
  ),
);

  }
  
  Widget _buildUserCard(BuildContext context, dynamic authState, WidgetRef ref) {  // ✅ Add ref parameter
    final isGuest = authState.isGuest;
    final user = authState.user;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundImage: user?.photoUrl != null
                  ? NetworkImage(user!.photoUrl!)
                  : null,
              child: user?.photoUrl == null
                  ? Icon(
                      isGuest ? Icons.person_outline : Icons.person,
                      size: 30,
                    )
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isGuest ? 'Guest User' : (user?.displayName ?? 'User'),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isGuest
                        ? 'Login to unlock all features'
                        : user?.email ?? 'Logged in',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (!isGuest && user != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: user.isPremium 
                                ? Colors.amber.shade100
                                : Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            user.isPremium ? '👑 Premium' : 'Free',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: user.isPremium ? Colors.amber.shade900 : Colors.grey.shade700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Quizzes: ${user.quizzesTaken}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (isGuest)
              ElevatedButton(
                onPressed: () => Navigator.pushNamed(context, '/login'),
                child: const Text('Login'),
              )
            else
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () {
                  // Show confirmation dialog
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Sign Out'),
                      content: const Text('Are you sure you want to sign out?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () {
                            ref.read(authViewModelProvider.notifier).signOut();  // ✅ Now ref is available
                            Navigator.pop(context);
                          },
                          child: const Text('Sign Out'),
                        ),
                      ],
                    ),
                  );
                },
                tooltip: 'Sign Out',
              ),
          ],
        ),
      ),
    );
  }
  
Widget _buildQuickActions(BuildContext context, dynamic authState) {
  return Column(
    children: [
      Row(
        children: [
          Expanded(
            child: _buildActionCard(
              context,
              icon: Icons.quiz,
              label: 'Random Quiz',
              onTap: () => Navigator.pushNamed(context, '/quiz'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildActionCard(
              context,
              icon: Icons.history,  // ✅ History icon
              label: 'Quiz History',
              onTap: () => Navigator.pushNamed(context, '/history'),  // ✅ Navigate to history
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: _buildActionCard(
              context,
              icon: Icons.trending_down,
              label: 'Weak Topics',
              onTap: authState.isGuest
                  ? null
                  : () => Navigator.pushNamed(context, '/weak-topics'),
              disabled: authState.isGuest,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildActionCard(
              context,
              icon: Icons.analytics,
              label: 'Analytics',
              onTap: null,  // Coming soon
              disabled: true,
            ),
          ),
        ],
      ),
    ],
  );
}


  Widget _buildActionCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    VoidCallback? onTap,
    bool disabled = false,
  }) {
    return Card(
      child: InkWell(
        onTap: disabled ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Icon(
                icon,
                size: 40,
                color: disabled
                    ? Colors.grey
                    : Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: disabled ? Colors.grey : null,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (disabled) ...[
                const SizedBox(height: 4),
                const Icon(Icons.lock, size: 16, color: Colors.grey),
              ],
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildSubjectGrid(BuildContext context, List<dynamic> subjects) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: subjects.length,
      itemBuilder: (context, index) {
        final subjectCard = subjects[index];
        return _buildSubjectCard(context, subjectCard);
      },
    );
  }
  
  Widget _buildSubjectCard(BuildContext context, dynamic subjectCard) {
    final subject = subjectCard.subject as SEBISubject;
    
    return Card(
      child: InkWell(
        onTap: () {
          Navigator.pushNamed(
            context,
            '/quiz',
            arguments: {'subject': subject.name},
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      subject.displayName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '${subject.weightage}%',
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${subjectCard.questionCount} Qs',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Icon(Icons.arrow_forward, size: 20),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}



