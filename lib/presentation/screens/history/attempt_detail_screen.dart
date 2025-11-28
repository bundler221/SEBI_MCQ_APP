import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/entities/attempt.dart';
import '../../../domain/entities/question.dart';
import '../../providers.dart';

class AttemptDetailScreen extends ConsumerStatefulWidget {
  final Attempt attempt;
  
  const AttemptDetailScreen({
    Key? key,
    required this.attempt,
  }) : super(key: key);
  
  @override
  ConsumerState<AttemptDetailScreen> createState() => _AttemptDetailScreenState();
}

class _AttemptDetailScreenState extends ConsumerState<AttemptDetailScreen> {
  List<Question> _questions = [];
  bool _isLoading = true;
  
  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }
  
  Future<void> _loadQuestions() async {
    setState(() => _isLoading = true);
    
    try {
      final questionRepo = ref.read(questionRepositoryProvider);
      final loadedQuestions = <Question>[];
      
      for (final result in widget.attempt.questionResults) {
        try {
          final question = await questionRepo.getQuestionById(result.questionId);
          loadedQuestions.add(question);
        } catch (e) {
          // Question not found, skip
        }
      }
      
      setState(() {
        _questions = loadedQuestions;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Review'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              // Share functionality
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Share feature coming soon!')),
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildScoreHeader(context),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _questions.length,
                    itemBuilder: (context, index) {
                      final question = _questions[index];
                      final result = widget.attempt.questionResults[index];
                      
                      return _buildQuestionCard(
                        context,
                        question,
                        result,
                        index + 1,
                      );
                    },
                  ),
                ),
              ],
            ),
      bottomNavigationBar: _buildBottomBar(context),
    );
  }
  
  Widget _buildScoreHeader(BuildContext context) {
    final percentage = widget.attempt.percentage;
    Color scoreColor;
    String grade;
    
    if (percentage >= 90) {
      scoreColor = Colors.green;
      grade = 'Excellent! 🏆';
    } else if (percentage >= 75) {
      scoreColor = Colors.blue;
      grade = 'Great Job! 👏';
    } else if (percentage >= 60) {
      scoreColor = Colors.orange;
      grade = 'Good Effort! 👍';
    } else {
      scoreColor = Colors.red;
      grade = 'Keep Practicing! 💪';
    }
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            scoreColor.withOpacity(0.8),
            scoreColor,
          ],
        ),
      ),
      child: Column(
        children: [
          Text(
            '${widget.attempt.score}/${widget.attempt.totalQuestions}',
            style: const TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            '${percentage.toStringAsFixed(1)}%',
            style: const TextStyle(
              fontSize: 24,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            grade,
            style: const TextStyle(
              fontSize: 18,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildQuestionCard(
    BuildContext context,
    Question question,
    dynamic result,
    int questionNumber,
  ) {
    final isCorrect = result.isCorrect;
    final selectedAnswer = result.selectedAnswer;
    final correctAnswer = question.answer;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Question number and status
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isCorrect ? Colors.green : Colors.red,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isCorrect ? Icons.check_circle : Icons.cancel,
                        color: Colors.white,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Q$questionNumber',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Chip(
                  label: Text(question.difficulty),
                  backgroundColor: _getDifficultyColor(question.difficulty),
                  labelStyle: const TextStyle(
                    fontSize: 11,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Question text
            Text(
              question.question,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            
            // Options
            ...List.generate(question.options.length, (index) {
              final isSelected = index == selectedAnswer;
              final isCorrectOption = index == correctAnswer;
              
              Color? backgroundColor;
              Color? borderColor;
              IconData? icon;
              
              if (isSelected && isCorrect) {
                backgroundColor = Colors.green.withOpacity(0.1);
                borderColor = Colors.green;
                icon = Icons.check_circle;
              } else if (isSelected && !isCorrect) {
                backgroundColor = Colors.red.withOpacity(0.1);
                borderColor = Colors.red;
                icon = Icons.cancel;
              } else if (isCorrectOption) {
                backgroundColor = Colors.green.withOpacity(0.1);
                borderColor = Colors.green;
                icon = Icons.check_circle;
              }
              
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  border: Border.all(
                    color: borderColor ?? Colors.grey.shade300,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: borderColor?.withOpacity(0.2),
                      ),
                      child: Text(
                        String.fromCharCode(65 + index), // A, B, C, D
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: borderColor ?? Colors.grey,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        question.options[index],
                        style: TextStyle(
                          fontWeight: (isSelected || isCorrectOption) 
                              ? FontWeight.bold 
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                    if (icon != null)
                      Icon(icon, color: borderColor, size: 20),
                  ],
                ),
              );
            }),
            
            // Explanation
            // Around line 298-345, replace the explanation and tags section:

            // Explanation
            // Explanation
if (question.explanation.isNotEmpty) ...[
  const Divider(height: 24),
  Row(
    children: [
      Icon(Icons.info_outline, size: 20, color: Colors.blue.shade700),
      const SizedBox(width: 8),
      Text(
        'Explanation',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.blue.shade700,
        ),
      ),
    ],
  ),
  const SizedBox(height: 8),
  Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.blue.shade50,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      question.explanation,
      style: TextStyle(color: Colors.blue.shade900),
    ),
  ),
],

// Topic tags
const SizedBox(height: 12),
Wrap(
  spacing: 8,
  children: [
    if (question.tags.topic.isNotEmpty)
      Chip(
        label: Text(question.tags.topic),
        backgroundColor: Colors.grey.shade200,
        labelStyle: const TextStyle(fontSize: 11),
      ),
    if (question.tags.subtopic.isNotEmpty)
      Chip(
        label: Text(question.tags.subtopic),
        backgroundColor: Colors.grey.shade200,
        labelStyle: const TextStyle(fontSize: 11),
      ),
  ],
),


          ],  
        ),
      ),
    );
  }
  
  Color _getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return Colors.green;
      case 'medium':
        return Colors.orange;
      case 'hard':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
  
  Widget _buildBottomBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.pushReplacementNamed(
                  context,
                  '/quiz',
                  arguments: {'subject': widget.attempt.subject},
                );
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry Quiz'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/',
                  (route) => false,
                );
              },
              icon: const Icon(Icons.home),
              label: const Text('Home'),
            ),
          ),
        ],
      ),
    );
  }
}
