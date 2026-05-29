
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../providers/game_provider.dart';

class QuestionCardWidget extends StatefulWidget {
  const QuestionCardWidget({super.key});

  @override
  State<QuestionCardWidget> createState() => _QuestionCardWidgetState();
}

class _QuestionCardWidgetState extends State<QuestionCardWidget> {
  // Track which question index we've already shown dialogs/snackbars for,
  // so we don't re-trigger on every rebuild.
  int? _dialogShownForQuestion;
  bool _timerSnackbarShownForQuestion = false;
  int? _snackbarShownForQuestionIndex;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    final game = provider.game!;
    final question = game.currentQ;

    if (question == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final timeS = provider.timeRemainingS;
    final timeMs = provider.timeRemainingMs;
    final timeFraction = timeMs / 15000.0;

    // Showing answer result dialog once per question 
    if (provider.hasAnswered &&
        provider.lastAnswerCorrect != null &&
        _dialogShownForQuestion != game.currentQuestion) {
      _dialogShownForQuestion = game.currentQuestion;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _showAnswerDialog(
          context: context,
          correct: provider.lastAnswerCorrect!,
          points: provider.lastPointsEarned ?? 0,
        );
      });
    }

  // Showing "Answer submitted" SnackBar once per question after answering 
if (provider.hasAnswered &&
    _snackbarShownForQuestionIndex != game.currentQuestion) {
  _snackbarShownForQuestionIndex = game.currentQuestion;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white, size: 18),
            SizedBox(width: 10),
            Text('Answer submitted! Waiting for others…'),
          ],
        ),
        duration: Duration(seconds: 5),
        behavior: SnackBarBehavior.floating,
      ),
    );
  });
}

    Color timerColor;
    if (timeS > 10) {
      timerColor = AppTheme.success;
    } else if (timeS > 5) {
      timerColor = AppTheme.warning;
    } else {
      timerColor = AppTheme.danger;
    }

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: question progress + timer
              Row(
                children: [
                  Text(
                    'Q ${game.currentQuestion + 1} / ${game.questions.length}',
                    style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500),
                  ),
                  const Spacer(),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 300),
                    style: TextStyle(
                      fontSize: timeS <= 5 ? 28 : 24,
                      fontWeight: FontWeight.w900,
                      color: timerColor,
                    ),
                    child: Text('${timeS}s'),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // Timer progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: timeFraction,
                  minHeight: 6,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(timerColor),
                ),
              ),

              const SizedBox(height: 20),

              // Question text
              Text(
                question.text,
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold, height: 1.4),
              ),

              const SizedBox(height: 24),

              // Answer options
              ...List.generate(question.options.length, (i) {
                return _OptionButton(
                  index: i,
                  label: question.options[i],
                  questionIndex: game.currentQuestion,
                );
              }),

              
              if (provider.timeRemainingMs == 0 && !provider.hasAnswered)
                _StatusBanner(
                  icon: Icons.timer_off,
                  message: "Time's up! Waiting for next question…",
                  color: AppTheme.danger,
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAnswerDialog({
    required BuildContext context,
    required bool correct,
    required int points,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Text(
              correct ? '✅ Correct!' : '❌ Wrong!',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: correct ? Colors.green[700] : Colors.red[700],
              ),
            ),
          ],
        ),
        content: Text(
          correct
              ? 'You earned +$points points!'
              : 'Better luck on the next one.',
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: correct ? Colors.green : Colors.red,
              minimumSize: const Size(double.infinity, 44),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text(
              'OK',
              style:
                  TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionButton extends StatelessWidget {
  final int index;
  final String label;
  final int questionIndex;

  const _OptionButton({
    required this.index,
    required this.label,
    required this.questionIndex,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    final disabled = provider.hasAnswered || provider.timeRemainingMs == 0;
    final isSelected = provider.selectedAnswer == index;

    Color borderColor = Colors.grey[300]!;
    Color bgColor = Colors.white;
    Color textColor = Colors.black87;

    if (isSelected) {
      borderColor = AppTheme.primary;
      bgColor = const Color(0xFFDBEAFE);
      textColor = const Color(0xFF1E40AF);
    } else if (disabled) {
      bgColor = Colors.grey[50]!;
      textColor = Colors.grey[400]!;
    }

    final letters = ['A', 'B', 'C', 'D', 'E'];

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: bgColor,
          border: Border.all(color: borderColor, width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: disabled ? null : () => provider.submitAnswer(index),
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor:
                        isSelected ? AppTheme.primary : Colors.grey[200],
                    child: Text(
                      letters[index],
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : Colors.grey[700],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(label,
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: textColor)),
                  ),
                  if (isSelected)
                    Icon(Icons.check, size: 20, color: AppTheme.primary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  final IconData icon;
  final String message;
  final Color color;

  const _StatusBanner(
      {required this.icon, required this.message, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Expanded(
              child: Text(message,
                  style:
                      TextStyle(color: color, fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}