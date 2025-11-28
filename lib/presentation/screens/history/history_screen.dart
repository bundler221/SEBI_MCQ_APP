import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/error_widget.dart';
import '../../../core/constants/app_constants.dart';
import '../../providers.dart';
import '../../viewmodels/history_viewmodel.dart';
import 'attempt_detail_screen.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({Key? key}) : super(key: key);
  
  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    // Auto-load history when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(historyViewModelProvider.notifier).loadHistory();
    });
  }
  
  @override
  Widget build(BuildContext context) {
    final historyState = ref.watch(historyViewModelProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sort),
            onPressed: () => _showSortDialog(context, ref),
            tooltip: 'Sort',
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterDialog(context, ref),
            tooltip: 'Filter',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(historyViewModelProvider.notifier).refresh(),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: historyState.isLoading
          ? const LoadingWidget(message: 'Loading quiz history...')
          : historyState.error != null
              ? ErrorDisplayWidget(
                  message: historyState.error!,
                  onRetry: () => ref.read(historyViewModelProvider.notifier).refresh(),
                )
              : historyState.attempts.isEmpty
                  ? _buildEmptyState(context)
                  : Column(
                      children: [
                        _buildStatsCard(context, historyState),
                        if (historyState.filterSubject != null)
                          _buildFilterChip(context, ref, historyState),
                        Expanded(
                          child: RefreshIndicator(
                            onRefresh: () async => 
                                ref.read(historyViewModelProvider.notifier).refresh(),
                            child: ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: historyState.filteredAttempts.length,
                              itemBuilder: (context, index) {
                                final attempt = historyState.filteredAttempts[index];
                                return _buildAttemptCard(context, attempt);
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
    );
  }
  
  Widget _buildStatsCard(BuildContext context, HistoryState state) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primaryContainer,
            Theme.of(context).colorScheme.secondaryContainer,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                context,
                icon: Icons.quiz,
                label: 'Total',
                value: '${state.totalAttempts}',
              ),
              _buildStatItem(
                context,
                icon: Icons.percent,
                label: 'Avg Score',
                value: '${state.averageScore.toStringAsFixed(1)}%',
              ),
              _buildStatItem(
                context,
                icon: Icons.cloud_done,
                label: 'Synced',
                value: '${state.syncedCount}',
                color: Colors.green,
              ),
            ],
          ),
          if (state.pendingCount > 0) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.cloud_upload, size: 16, color: Colors.orange),
                const SizedBox(width: 8),
                Text(
                  '${state.pendingCount} pending sync',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.orange.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
  
  Widget _buildStatItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    Color? color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
  
  Widget _buildFilterChip(BuildContext context, WidgetRef ref, HistoryState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Chip(
            avatar: const Icon(Icons.filter_list, size: 18),
            label: Text('Subject: ${state.filterSubject}'),
            onDeleted: () => ref.read(historyViewModelProvider.notifier).clearFilter(),
          ),
        ],
      ),
    );
  }
  
  Widget _buildAttemptCard(BuildContext context, dynamic attempt) {
    final dateFormat = DateFormat('MMM dd, yyyy • hh:mm a');
    final isSynced = attempt.status == 'synced';
    
    Color scoreColor;
    IconData scoreIcon;
    
    if (attempt.percentage >= 80) {
      scoreColor = Colors.green;
      scoreIcon = Icons.emoji_events;
    } else if (attempt.percentage >= 60) {
      scoreColor = Colors.orange;
      scoreIcon = Icons.thumb_up;
    } else {
      scoreColor = Colors.red;
      scoreIcon = Icons.trending_down;
    }
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          // Navigate to detail screen
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AttemptDetailScreen(attempt: attempt),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      attempt.subject ?? 'Mixed',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    isSynced ? Icons.cloud_done : Icons.cloud_upload,
                    size: 18,
                    color: isSynced ? Colors.green : Colors.orange,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isSynced ? 'Synced' : 'Pending',
                    style: TextStyle(
                      fontSize: 11,
                      color: isSynced ? Colors.green : Colors.orange,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(scoreIcon, color: scoreColor, size: 40),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              '${attempt.score}/${attempt.totalQuestions}',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: scoreColor,
                                  ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: scoreColor.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${attempt.percentage.toStringAsFixed(1)}%',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: scoreColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          dateFormat.format(attempt.createdAtClient),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.grey.shade600,
                              ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios, size: 16),
                ],
              ),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildQuickStat(
                    context,
                    icon: Icons.check_circle,
                    label: 'Correct',
                    value: '${attempt.score}',
                    color: Colors.green,
                  ),
                  _buildQuickStat(
                    context,
                    icon: Icons.cancel,
                    label: 'Incorrect',
                    value: '${attempt.incorrectCount}',
                    color: Colors.red,
                  ),
                  _buildQuickStat(
                    context,
                    icon: Icons.question_mark,
                    label: 'Questions',
                    value: '${attempt.totalQuestions}',
                    color: Colors.blue,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildQuickStat(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ],
    );
  }
  
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history,
              size: 100,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 24),
            Text(
              'No Quiz History Yet',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Text(
              'Take your first quiz to see your history here!',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.grey.shade600,
                  ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.quiz),
              label: const Text('Start a Quiz'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  void _showSortDialog(BuildContext context, WidgetRef ref) {
    final currentSort = ref.read(historyViewModelProvider).sortBy;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sort By'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildSortOption(
              context,
              ref,
              HistorySortOption.dateNewest,
              'Newest First',
              Icons.arrow_downward,
              currentSort,
            ),
            _buildSortOption(
              context,
              ref,
              HistorySortOption.dateOldest,
              'Oldest First',
              Icons.arrow_upward,
              currentSort,
            ),
            _buildSortOption(
              context,
              ref,
              HistorySortOption.scoreHighest,
              'Highest Score',
              Icons.trending_up,
              currentSort,
            ),
            _buildSortOption(
              context,
              ref,
              HistorySortOption.scoreLowest,
              'Lowest Score',
              Icons.trending_down,
              currentSort,
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildSortOption(
    BuildContext context,
    WidgetRef ref,
    HistorySortOption option,
    String label,
    IconData icon,
    HistorySortOption currentSort,
  ) {
    final isSelected = option == currentSort;
    
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected ? Theme.of(context).colorScheme.primary : null,
      ),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? Theme.of(context).colorScheme.primary : null,
        ),
      ),
      trailing: isSelected
          ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
          : null,
      onTap: () {
        ref.read(historyViewModelProvider.notifier).setSortOption(option);
        Navigator.pop(context);
      },
    );
  }
  
  void _showFilterDialog(BuildContext context, WidgetRef ref) {
    final subjects = SEBISubject.values.map((s) => s.name).toList();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter by Subject'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.clear_all),
              title: const Text('All Subjects'),
              onTap: () {
                ref.read(historyViewModelProvider.notifier).clearFilter();
                Navigator.pop(context);
              },
            ),
            const Divider(),
            ...subjects.map((subject) => ListTile(
              leading: const Icon(Icons.book),
              title: Text(subject),
              onTap: () {
                ref.read(historyViewModelProvider.notifier).setSubjectFilter(subject);
                Navigator.pop(context);
              },
            )),
          ],
        ),
      ),
    );
  }
}
