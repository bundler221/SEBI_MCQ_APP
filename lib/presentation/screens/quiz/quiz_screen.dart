import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/error_widget.dart';
import '../../providers.dart';
import '../../widgets/question_card.dart';
import '../../widgets/max_banner_ad_widget.dart'; // ✅ Add this import


class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({Key? key}) : super(key: key);
  
  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}


class _QuizScreenState extends ConsumerState<QuizScreen> {
  String? _subject;
  
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    _subject = args?['subject'] as String?;
    
    // Load quiz on first build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(quizViewModelProvider.notifier).loadQuiz(subject: _subject);
    });
  }
  
  @override
  Widget build(BuildContext context) {
    final quizState = ref.watch(quizViewModelProvider);
    
    if (quizState.isCompleted && quizState.completedAttempt != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(resultsViewModelProvider.notifier).setAttempt(quizState.completedAttempt!);
        Navigator.pushReplacementNamed(context, '/results');
      });
    }
    
    return Scaffold(
      appBar: AppBar(
        title: Text(_subject != null ? 'Quiz: $_subject' : 'Quiz'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => _showExitDialog(context),
        ),
        actions: [
          if (quizState.questions.isNotEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  '${quizState.currentQuestionIndex + 1}/${quizState.questions.length}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
        ],
      ),
      body: Column(  // ✅ Wrap in Column
        children: [
          Expanded(  // ✅ Wrap main content in Expanded
            child: quizState.isLoading
                ? const LoadingWidget(message: 'Loading questions...')
                : quizState.error != null
                    ? ErrorDisplayWidget(
                        message: quizState.error!,
                        onRetry: () => ref.read(quizViewModelProvider.notifier).loadQuiz(subject: _subject),
                      )
                    : quizState.questions.isEmpty
                        ? const ErrorDisplayWidget(
                            message: 'No questions available',
                            icon: Icons.quiz_outlined,
                          )
                        : Column(
                            children: [
                              Expanded(
                                child: SingleChildScrollView(
                                  padding: const EdgeInsets.all(16),
                                  child: QuestionCard(
                                    question: quizState.currentQuestion!,
                                    selectedAnswer: quizState.currentAnswer,
                                    onAnswerSelected: (index) {
                                      ref.read(quizViewModelProvider.notifier).selectAnswer(index);
                                    },
                                  ),
                                ),
                              ),
                              _buildNavigationBar(context, quizState),
                            ],
                          ),
          ),
          
          // ✅ Add Banner Ad at bottom
          const MAXBannerAdWidget(),
        ],
      ),
    );
  }
  
  Widget _buildNavigationBar(BuildContext context, dynamic quizState) {
    final quizNotifier = ref.read(quizViewModelProvider.notifier);
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: quizState.canGoPrevious
                  ? () => quizNotifier.previousQuestion()
                  : null,
              icon: const Icon(Icons.arrow_back),
              label: const Text('Previous'),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: quizState.canGoNext
                ? ElevatedButton.icon(
                    onPressed: () => quizNotifier.nextQuestion(),
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Next'),
                  )
                : ElevatedButton.icon(
                    onPressed: quizState.canSubmit
                        ? () => _showSubmitDialog(context)
                        : null,
                    icon: quizState.isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check),
                    label: const Text('Submit'),
                  ),
          ),
        ],
      ),
    );
  }
  
  void _showExitDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exit Quiz?'),
        content: const Text('Your progress will be lost if you exit now.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Exit'),
          ),
        ],
      ),
    );
  }
  
  void _showSubmitDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Submit Quiz?'),
        content: const Text('Are you ready to submit your answers?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(quizViewModelProvider.notifier).submitQuiz(subject: _subject);
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }
}
