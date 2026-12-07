import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/quiz_answer_utils.dart';
import '../../../shared/data/sample_data.dart';
import 'celebration_animation.dart';

class RewardScreenView extends StatelessWidget {
  const RewardScreenView({
    super.key,
    required this.course,
    required this.activeQuestions,
    required this.correctAnswersCount,
    required this.pointsAccumulated,
    required this.userAnswers,
    required this.onRestart,
    required this.onChooseAnotherSubject,
  });

  final CourseItem course;
  final List<QuizQuestion> activeQuestions;
  final int correctAnswersCount;
  final int pointsAccumulated;
  final List<List<String>?> userAnswers;
  final VoidCallback onRestart;
  final VoidCallback onChooseAnotherSubject;

  @override
  Widget build(BuildContext context) {
    final double successRate = activeQuestions.isNotEmpty
        ? (correctAnswersCount / activeQuestions.length)
        : 0.0;
    final int percent = (successRate * 100).toInt();
    final bool isSuccess = percent >= 50;

    String quote;
    if (percent == 100) {
      quote = "Félicitations ! Vous avez obtenu un score parfait sur ce quiz.";
    } else if (percent >= 50) {
      quote =
          "Très bon travail ! Continuez à progresser dans vos révisions de droit.";
    } else {
      quote =
          "Continuez d'apprendre ! Relisez la fiche de cours associée à cette leçon, puis retentez l'évaluation pour vous améliorer.";
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(24, 22, 24, 26),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('⚖️', style: TextStyle(fontSize: 22)),
                            const SizedBox(width: 8),
                            Text(
                              'RÉSULTAT DU QUIZ',
                              style: TextStyle(
                                color: AppColors.accent,
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        CelebrationAnimation(isSuccess: isSuccess),
                        const SizedBox(height: 10),
                        Text(
                          percent == 100
                              ? 'Parfait !'
                              : isSuccess
                              ? 'Bien joué !'
                              : 'Quiz terminé',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          course.title,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white70,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _buildStatColumn(
                                  'Bonnes réponses',
                                  '$correctAnswersCount/${activeQuestions.length}',
                                ),
                              ),
                              Container(
                                height: 38,
                                width: 1,
                                color: AppColors.border,
                              ),
                              Expanded(
                                child: _buildStatColumn(
                                  'Points',
                                  '$pointsAccumulated',
                                ),
                              ),
                              Container(
                                height: 38,
                                width: 1,
                                color: AppColors.border,
                              ),
                              Expanded(
                                child: _buildStatColumn(
                                  'Réussite',
                                  '$percent%',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isSuccess
                                  ? const Color(0xFFFFF5D6)
                                  : AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  isSuccess
                                      ? Icons.auto_awesome_rounded
                                      : Icons.menu_book_rounded,
                                  color: AppColors.primary,
                                  size: 24,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    quote,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      color: AppColors.text,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: onRestart,
                      icon: const Icon(Icons.replay_rounded, size: 22),
                      label: const Text(
                        'Recommencer le quiz',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 19),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _showCorrectionDialog(context),
                      icon: const Icon(Icons.fact_check_rounded, size: 22),
                      label: const Text(
                        'Voir la correction',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        backgroundColor: AppColors.primaryLight,
                        side: const BorderSide(color: AppColors.primaryLight),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      onPressed: onChooseAnotherSubject,
                      icon: const Icon(Icons.balance_rounded, size: 22),
                      label: const Text(
                        'Choisir un autre sujet',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        backgroundColor: AppColors.accent.withValues(
                          alpha: 0.2,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showCorrectionDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 24,
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 620, maxHeight: 680),
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.fact_check_rounded,
                      color: AppColors.primary,
                      size: 26,
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Correction du quiz',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Voici les bonnes réponses et les explications associées à chaque question.',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.muted,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.separated(
                    padding: EdgeInsets.zero,
                    itemCount: activeQuestions.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final question = activeQuestions[index];
                      final selectedAnswers = userAnswers[index];
                      final isCorrect = areQuizAnswersEqual(
                        selectedAnswers,
                        question.correctAnswers,
                      );

                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isCorrect
                              ? AppColors.successLight.withValues(alpha: 0.25)
                              : AppColors.errorLight.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isCorrect
                                ? AppColors.success.withValues(alpha: 0.35)
                                : AppColors.error.withValues(alpha: 0.35),
                            width: 1.2,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryLight,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '${index + 1}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    question.prompt,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.text,
                                      height: 1.35,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            if (selectedAnswers != null &&
                                selectedAnswers.isNotEmpty)
                              Text(
                                'Votre réponse : ${selectedAnswers.join(' / ')}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: isCorrect
                                      ? AppColors.success
                                      : AppColors.error,
                                ),
                              ),
                            const SizedBox(height: 8),
                            Text(
                              'Bonne réponse : ${question.correctAnswers.join(' / ')}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.success,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                question.explanation,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.text,
                                  height: 1.45,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatColumn(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.muted,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 22,
            color: AppColors.primary,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}
