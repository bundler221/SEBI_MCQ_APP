import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers.dart';

class ResultsScreen extends ConsumerWidget {
  const ResultsScreen({Key? key}) : super(key: key);
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resultsState = ref.watch(resultsViewModelProvider);
    
    if (resultsState.attempt == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Results')),
        body: const Center(child: Text('No results available')),
      );
    }
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Results'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _buildScoreCard(context, resultsState),
            const SizedBox(height: 24),
            _buildStatsGrid(context, ref, resultsState),  // ✅ Pass ref here
            const SizedBox(height: 32),
            _buildActions(context, ref),
          ],
        ),
      ),
    );
  }
  
  Widget _buildScoreCard(BuildContext context, dynamic resultsState) {
    final percentage = resultsState.percentage;
    final grade = resultsState.grade;
    
    Color scoreColor;
    IconData icon;
    
    if (percentage >= 70) {
      scoreColor = Colors.green;
      icon = Icons.emoji_events;
    } else if (percentage >= 50) {
      scoreColor = Colors.orange;
      icon = Icons.thumb_up;
    } else {
      scoreColor = Colors.red;
      icon = Icons.sentiment_dissatisfied;
    }
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(icon, size: 80, color: scoreColor),
            const SizedBox(height: 16),
            Text(
              '${percentage.toStringAsFixed(1)}%',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: scoreColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Grade: $grade',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Text(
              '${resultsState.correctAnswers} out of ${resultsState.totalQuestions} correct',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildStatsGrid(
    BuildContext context,
    WidgetRef ref,  // ✅ Add ref parameter here
    dynamic resultsState,
  ) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            context,
            ref,  // ✅ Pass ref here
            icon: Icons.check_circle,
            label: 'Correct',
            value: '${resultsState.correctAnswers}',
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            context,
            ref,  // ✅ Pass ref here
            icon: Icons.cancel,
            label: 'Incorrect',
            value: '${resultsState.incorrectAnswers}',
            color: Colors.red,
          ),
        ),
      ],
    );
  }
  
  Widget _buildStatCard(
    BuildContext context,
    WidgetRef ref,
    {
      required IconData icon,
      required String label,
      required String value,
      required Color color,
    }
  ) {
    return InkWell(
      onTap: () {
        // Navigate to history page
        Navigator.pushReplacementNamed(context, '/history');
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildActions(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              ref.read(resultsViewModelProvider.notifier).clear();
              ref.read(quizViewModelProvider.notifier).reset();
              Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
            },
            icon: const Icon(Icons.home),
            label: const Text('Back to Home'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.all(16),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              ref.read(resultsViewModelProvider.notifier).clear();
              ref.read(quizViewModelProvider.notifier).reset();
              Navigator.pushReplacementNamed(context, '/quiz');
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Take Another Quiz'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.all(16),
            ),
          ),
        ),
      ],
    );
  }
}
