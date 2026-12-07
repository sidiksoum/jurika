import 'package:jurika/core/constants/app_colors.dart';
import 'package:jurika/features/shared/data/sample_data.dart';
import 'package:jurika/core/services/firebase_service.dart';
import 'package:jurika/core/services/database_helper.dart';
import 'package:jurika/features/progress/presentation/pages/progress_screen.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.onLogout});
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppUser?>(
      valueListenable: currentSessionUserNotifier,
      builder: (context, liveUser, _) {
        final user =
            liveUser ??
            currentUser ??
            AppUser(
              name: "Étudiant Jurika",
              email: "non connecté",
              level: "L1",
              filiere: "Droit général",
              premium: false,
              isActive: true,
            );

        return Scaffold(
          backgroundColor: AppColors.background,
          body: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  24,
                  MediaQuery.of(context).padding.top + 16,
                  24,
                  12,
                ),
                child: const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Mon profil',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: MediaQuery.of(context).size.width * 0.025,
                    vertical: 20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(28),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 34,
                                    backgroundColor: AppColors.primaryLight,
                                    child: const Icon(
                                      Icons.person_rounded,
                                      color: AppColors.primary,
                                      size: 40,
                                    ),
                                  ),
                                  const SizedBox(width: 18),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          user.name,
                                          style: const TextStyle(
                                            fontSize: 22,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.text,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          user.email,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: AppColors.muted,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 22),
                              const Divider(),
                              const SizedBox(height: 14),
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                alignment: WrapAlignment.start,
                                children: [
                                  Chip(
                                    label: Text(
                                      user.level,
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                    avatar: const Icon(
                                      Icons.school_rounded,
                                      size: 16,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  Chip(
                                    label: Text(
                                      user.filiere,
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                    avatar: const Icon(
                                      Icons.balance_rounded,
                                      size: 16,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  Chip(
                                    label: Text(
                                      user.premium ? 'Premium ✨' : 'Gratuit',
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                    backgroundColor: user.premium
                                        ? AppColors.successLight
                                        : Colors.grey.shade100,
                                    labelStyle: TextStyle(
                                      color: user.premium
                                          ? AppColors.success
                                          : AppColors.muted,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    avatar: Icon(
                                      user.premium
                                          ? Icons.workspace_premium_rounded
                                          : Icons.person_outline_rounded,
                                      size: 16,
                                      color: user.premium
                                          ? AppColors.success
                                          : AppColors.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),
                      Card(
                        margin: EdgeInsets.zero,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(24),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    ProgressScreen(onLogout: onLogout),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Row(
                              children: [
                                Container(
                                  width: 46,
                                  height: 46,
                                  decoration: BoxDecoration(
                                    color: AppColors.successLight,
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: const Icon(
                                    Icons.insights_rounded,
                                    color: AppColors.success,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Ma progression',
                                        style: TextStyle(
                                          color: AppColors.primary,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      SizedBox(height: 3),
                                      Text(
                                        'Résultats, activité et matières à renforcer',
                                        style: TextStyle(
                                          color: AppColors.muted,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  color: AppColors.muted,
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 28),

                      const Text(
                        'Mes Succès & Badges',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 14),
                      FutureBuilder<Map<String, dynamic>>(
                        future: () async {
                          final userId =
                              liveUser?.id ?? currentUser?.id ?? 'guest';
                          final readCourses = await DatabaseHelper.instance
                              .getTotalReadCoursesCount(userId);
                          final offlineQuizzes = await DatabaseHelper.instance
                              .getOfflineQuizCount(userId);
                          final topCourses = await DatabaseHelper.instance
                              .getTop3BestCourses(userId);
                          final bestQuiz = topCourses.isNotEmpty
                              ? "${topCourses[0]['title']} (${topCourses[0]['score']}%)"
                              : "Aucun quiz validé";
                          return {
                            'readCourses': readCourses,
                            'bestQuiz': bestQuiz,
                            'offlineQuizzes': offlineQuizzes,
                          };
                        }(),
                        builder: (context, snapshot) {
                          if (snapshot.hasError) {
                            return const Card(
                              child: Padding(
                                padding: EdgeInsets.all(18),
                                child: Text(
                                  'Impossible de charger vos badges.',
                                  style: TextStyle(color: AppColors.muted),
                                ),
                              ),
                            );
                          }
                          if (!snapshot.hasData) {
                            return const Card(
                              child: Padding(
                                padding: EdgeInsets.all(24),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              ),
                            );
                          }

                          final data = snapshot.data!;
                          final readCourses = data['readCourses'] as int;
                          final bestQuiz = data['bestQuiz'] as String;
                          final offlineQuizzes = data['offlineQuizzes'] as int;

                          return Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                children: [
                                  _buildBadgeItem(
                                    icon: Icons.menu_book_rounded,
                                    color: AppColors.secondary,
                                    title: '$readCourses fiches lues',
                                    subtitle: readCourses > 0
                                        ? 'Cours consultés pendant au moins 30 secondes.'
                                        : 'Lis une fiche pour suivre tes premières révisions.',
                                  ),
                                  const Divider(height: 28),
                                  _buildBadgeItem(
                                    icon: Icons.stars_rounded,
                                    color: Colors.amber,
                                    title: 'As du Quiz',
                                    subtitle: 'Meilleur score : $bestQuiz.',
                                  ),
                                  const Divider(height: 28),
                                  _buildBadgeItem(
                                    icon: Icons.offline_bolt_rounded,
                                    color: AppColors.success,
                                    title: 'Guerrier Hors-ligne',
                                    subtitle:
                                        '$offlineQuizzes quiz complétés en mode déconnecté.',
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 38),

                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await FirebaseService().signOut();
                            onLogout();
                          },
                          icon: const Icon(
                            Icons.logout_rounded,
                            color: AppColors.error,
                            size: 20,
                          ),
                          label: const Text(
                            'Se déconnecter',
                            style: TextStyle(color: AppColors.error),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: AppColors.error,
                              width: 1.8,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 18),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBadgeItem({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 28),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(color: AppColors.muted, fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
