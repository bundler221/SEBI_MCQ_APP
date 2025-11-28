import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/error_widget.dart';
import '../../providers.dart';

class WeakTopicsScreen extends ConsumerStatefulWidget {
  const WeakTopicsScreen({Key? key}) : super(key: key);
  
  @override
  ConsumerState<WeakTopicsScreen> createState() => _WeakTopicsScreenState();
}

class _WeakTopicsScreenState extends ConsumerState<WeakTopicsScreen> {
  bool _isLoading = true;
  Map<String, dynamic> _weakTopics = {};
  String? _error;
  
  @override
  void initState() {
    super.initState();
    _loadWeakTopics();
  }
  
  Future<void> _loadWeakTopics() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    
    try {
      final useCase = ref.read(getWeakTopicsProvider);
      final topics = await useCase();
      
      setState(() {
        _weakTopics = topics;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load weak topics: $e';
        _isLoading = false;
      });
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authViewModelProvider);
    
    if (authState.isGuest) {
      return Scaffold(
        appBar: AppBar(title: const Text('Weak Topics')),
        body: _buildLockedScreen(context),
      );
    }
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weak Topics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadWeakTopics,
          ),
        ],
      ),
      body: _isLoading
          ? const LoadingWidget(message: 'Analyzing your performance...')
          : _error != null
              ? ErrorDisplayWidget(
                  message: _error!,
                  onRetry: _loadWeakTopics,
                )
              : _weakTopics.isEmpty
                  ? _buildEmptyState(context)
                  : _buildTopicsList(context),
    );
  }
  
  Widget _buildLockedScreen(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.lock_outline,
              size: 100,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
            ),
            const SizedBox(height: 24),
            Text(
              'Feature Locked',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Text(
              'Sign in to track your weak topics and improve your performance',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/login'),
              icon: const Icon(Icons.login),
              label: const Text('Sign In'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.check_circle_outline,
              size: 100,
              color: Colors.green,
            ),
            const SizedBox(height: 24),
            Text(
              'No Weak Topics Yet!',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Text(
              'Take some quizzes to identify areas for improvement',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/quiz'),
              icon: const Icon(Icons.quiz),
              label: const Text('Start Quiz'),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildTopicsList(BuildContext context) {
    final sortedTopics = _weakTopics.entries.toList()
      ..sort((a, b) => b.value.accuracy.compareTo(a.value.accuracy));
    
    final weakOnly = sortedTopics.where((e) => e.value.isWeak).toList();
    
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (weakOnly.isNotEmpty) ...[
          Text(
            'Topics Needing Attention',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
          ),
          const SizedBox(height: 12),
          ...weakOnly.map((entry) => _buildTopicCard(context, entry, true)),
          const SizedBox(height: 24),
        ],
        Text(
          'All Topics',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        ...sortedTopics.map((entry) => _buildTopicCard(context, entry, false)),
      ],
    );
  }
  
  Widget _buildTopicCard(BuildContext context, MapEntry<String, dynamic> entry, bool isWeak) {
    final topic = entry.key;
    final data = entry.value;
    final accuracy = data.accuracy;
    
    Color accuracyColor;
    if (accuracy >= 80) {
      accuracyColor = Colors.green;
    } else if (accuracy >= 60) {
      accuracyColor = Colors.orange;
    } else {
      accuracyColor = Colors.red;
    }
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: accuracyColor.withOpacity(0.2),
          child: Text(
            '${accuracy.toInt()}%',
            style: TextStyle(
              color: accuracyColor,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        title: Text(
          topic,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${data.correctCount}/${data.totalAttempted} correct • ${data.incorrectCount} mistakes',
        ),
        trailing: ElevatedButton(
          onPressed: () {
            Navigator.pushNamed(
              context,
              '/quiz',
              arguments: {'topic': topic},
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: isWeak ? Colors.red : null,
          ),
          child: const Text('Practice'),
        ),
      ),
    );
  }
}
