import 'package:flutter/material.dart';
import 'package:jurika/core/constants/app_colors.dart';
import 'package:jurika/core/services/database_helper.dart';
import 'package:jurika/core/services/firebase_service.dart';
import 'package:jurika/features/quiz/presentation/pages/quiz_screen.dart';
import 'package:jurika/features/shared/data/sample_data.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.onLogout, this.onOpenProfile});

  final VoidCallback onLogout;
  final VoidCallback? onOpenProfile;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppUser?>(
      valueListenable: currentSessionUserNotifier,
      builder: (context, liveUser, _) {
        final user = liveUser ?? currentUser;
        final userId = user?.id ?? 'guest';

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            bottom: false,
            child: FutureBuilder<_ProgressSummary>(
              future: _loadSummary(userId),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _buildErrorState();
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                return _buildDashboard(context, user, snapshot.data!);
              },
            ),
          ),
        );
      },
    );
  }

  Future<_ProgressSummary> _loadSummary(String userId) async {
    final history = await DatabaseHelper.instance.getQuizHistory(userId);
    final readCourses = await DatabaseHelper.instance.getTotalReadCoursesCount(
      userId,
    );

    var totalScore = 0;
    var totalQuestions = 0;
    final scoresByCourse = <String, List<int>>{};
    for (final attempt in history) {
      final score = attempt['score'] as int;
      final total = attempt['totalQuestions'] as int;
      final title = attempt['courseTitle'] as String;
      totalScore += score;
      totalQuestions += total;
      final totals = scoresByCourse.putIfAbsent(title, () => [0, 0]);
      totals[0] += score;
      totals[1] += total;
    }

    final performances =
        scoresByCourse.entries
            .where((entry) => entry.value[1] > 0)
            .map(
              (entry) => _CoursePerformance(
                title: entry.key,
                percentage: (entry.value[0] / entry.value[1] * 100).round(),
              ),
            )
            .toList()
          ..sort((a, b) => a.percentage.compareTo(b.percentage));

    return _ProgressSummary(
      history: history,
      quizCount: history.length,
      readCourseCount: readCourses,
      successRate: totalQuestions == 0
          ? 0
          : (totalScore / totalQuestions * 100).round(),
      answeredQuestions: totalQuestions,
      coursePerformances: performances,
    );
  }

  Widget _buildDashboard(
    BuildContext context,
    AppUser? user,
    _ProgressSummary summary,
  ) {
    final name = user?.name ?? 'Étudiant';
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InkWell(
                onTap: onOpenProfile,
                customBorder: const CircleBorder(),
                child: CircleAvatar(
                  radius: 30,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    initials.isEmpty ? 'J' : initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (user != null && user.email.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        user.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: 3),
                    Text(
                      '${user?.level ?? 'Licence 1'} · ${user?.filiere ?? 'Droit général'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  value: summary.answeredQuestions == 0
                      ? '—'
                      : '${summary.successRate}%',
                  label: 'Réussite aux quiz',
                  icon: Icons.insights_rounded,
                  color: AppColors.secondary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricCard(
                  value: '${summary.quizCount}',
                  label: 'Quiz terminés',
                  icon: Icons.quiz_rounded,
                  color: AppColors.purple,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  value: '${summary.readCourseCount}',
                  label: 'Fiches lues',
                  icon: Icons.menu_book_rounded,
                  color: AppColors.success,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricCard(
                  value: '${summary.answeredQuestions}',
                  label: 'Questions répondues',
                  icon: Icons.checklist_rounded,
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildWeeklyActivity(summary.history),
          const SizedBox(height: 16),
          _buildFocusCourses(summary.coursePerformances),
          const SizedBox(height: 16),
          _buildRecentHistory(summary.history),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const QuizScreen()),
                );
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Réviser mes points faibles'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                await FirebaseService().signOut();
                onLogout();
              },
              icon: const Icon(Icons.logout_rounded, color: AppColors.error),
              label: const Text(
                'Se déconnecter',
                style: TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.error, width: 1.5),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard({
    required String value,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 112),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.65)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 9),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 23,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.muted, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyActivity(List<Map<String, dynamic>> history) {
    final now = DateTime.now();
    final startOfWeek = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));
    final counts = List<int>.filled(7, 0);

    for (final attempt in history) {
      final timestamp = DateTime.tryParse(attempt['timestamp'] as String);
      if (timestamp == null) continue;
      final day = DateTime(timestamp.year, timestamp.month, timestamp.day);
      final offset = day.difference(startOfWeek).inDays;
      if (offset >= 0 && offset < counts.length) counts[offset]++;
    }

    final maxCount = counts.fold<int>(
      0,
      (max, count) => count > max ? count : max,
    );
    const labels = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

    return _buildSectionCard(
      title: 'Activité de la semaine',
      child: maxCount == 0
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Text(
                'Tes quiz de la semaine apparaîtront ici.',
                style: TextStyle(color: AppColors.muted, fontSize: 13),
              ),
            )
          : SizedBox(
              height: 126,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(7, (index) {
                  final count = counts[index];
                  final barHeight = count == 0
                      ? 8.0
                      : 22.0 + 65.0 * count / maxCount;
                  return Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          width: 25,
                          height: barHeight,
                          decoration: BoxDecoration(
                            color: count == 0
                                ? AppColors.border
                                : AppColors.success,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          labels[index],
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
    );
  }

  Widget _buildFocusCourses(List<_CoursePerformance> courses) {
    final needsWork = courses.where((course) => course.percentage < 70).take(3);

    return _buildSectionCard(
      title: 'À renforcer',
      child: courses.isEmpty
          ? const Text(
              'Termine un quiz pour découvrir les matières à retravailler.',
              style: TextStyle(color: AppColors.muted, fontSize: 13),
            )
          : needsWork.isEmpty
          ? const Text(
              'Aucune matière à renforcer pour le moment. Continue comme ça !',
              style: TextStyle(color: AppColors.muted, fontSize: 13),
            )
          : Column(
              children: needsWork
                  .map(
                    (course) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  course.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.text,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Text(
                                '${course.percentage}%',
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: course.percentage / 100,
                              minHeight: 7,
                              color: AppColors.accent,
                              backgroundColor: AppColors.border,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
    );
  }

  Widget _buildRecentHistory(List<Map<String, dynamic>> history) {
    return _buildSectionCard(
      title: 'Historique récent',
      child: history.isEmpty
          ? const Text(
              'Tes résultats de quiz apparaîtront ici.',
              style: TextStyle(color: AppColors.muted, fontSize: 13),
            )
          : Column(
              children: history.take(5).map((attempt) {
                final score = attempt['score'] as int;
                final total = attempt['totalQuestions'] as int;
                final percentage = total == 0
                    ? 0
                    : (score / total * 100).round();
                final title = attempt['courseTitle'] as String;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: percentage >= 50
                          ? AppColors.successLight
                          : AppColors.errorLight,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      percentage >= 50
                          ? Icons.check_rounded
                          : Icons.replay_rounded,
                      color: percentage >= 50
                          ? AppColors.success
                          : AppColors.error,
                      size: 21,
                    ),
                  ),
                  title: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.text,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    '$score / $total bonnes réponses',
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                  ),
                  trailing: Text(
                    '$percentage%',
                    style: TextStyle(
                      color: percentage >= 50
                          ? AppColors.success
                          : AppColors.error,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                );
              }).toList(),
            ),
    );
  }

  Widget _buildSectionCard({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.65)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(28),
        child: Text(
          'Impossible de charger votre progression. Vérifiez vos données et réessayez.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted),
        ),
      ),
    );
  }
}

class _ProgressSummary {
  const _ProgressSummary({
    required this.history,
    required this.quizCount,
    required this.readCourseCount,
    required this.successRate,
    required this.answeredQuestions,
    required this.coursePerformances,
  });

  final List<Map<String, dynamic>> history;
  final int quizCount;
  final int readCourseCount;
  final int successRate;
  final int answeredQuestions;
  final List<_CoursePerformance> coursePerformances;
}

class _CoursePerformance {
  const _CoursePerformance({required this.title, required this.percentage});

  final String title;
  final int percentage;
}
