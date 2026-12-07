import 'package:share_plus/share_plus.dart';
import 'package:jurika/core/constants/app_colors.dart';
import 'package:jurika/features/courses/presentation/pages/courses_screen.dart';
import 'package:jurika/features/courses/presentation/pages/course_details_screen.dart';
import 'package:jurika/features/profile/presentation/pages/profile_screen.dart';
import 'package:jurika/features/progress/presentation/pages/progress_screen.dart';
import 'package:jurika/features/quiz/presentation/pages/quiz_screen.dart';
import 'package:jurika/features/challenges/presentation/pages/challenge_screen.dart';
import 'package:jurika/features/shared/data/sample_data.dart';
import 'package:jurika/core/services/firebase_service.dart';
import 'package:jurika/core/services/database_helper.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.onLogout});
  final VoidCallback onLogout;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  late final List<Widget> _screens;
  bool _dismissedBanner = false;

  void _onTabChanged(int index) {
    setState(() {
      _currentIndex = index;
      _dismissedBanner = false; // Reactiver la banniere au changement d'onglet
    });
  }

  @override
  void initState() {
    super.initState();
    FirebaseService().startLivePremiumObserver();
    _screens = [
      HomeHomeScreen(onOpenTab: _onTabChanged),
      const CoursesScreen(),
      const QuizScreen(),
      const ChallengeScreen(),
      ProgressScreen(
        onLogout: widget.onLogout,
        onOpenProfile: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ProfileScreen(onLogout: widget.onLogout),
            ),
          );
        },
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppUser?>(
      valueListenable: currentSessionUserNotifier,
      builder: (context, user, child) {
        final isPremium = user?.premium ?? false;

        return Scaffold(
          body: ValueListenableBuilder<bool>(
            valueListenable: globalIsQuizActive,
            builder: (context, isQuizActive, child) {
              return Stack(
                children: [
                  IndexedStack(index: _currentIndex, children: _screens),
                  if (user != null &&
                      !isPremium &&
                      !_dismissedBanner &&
                      !isQuizActive)
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 16,
                      child: Card(
                        elevation: 8,
                        color: const Color(0xFFFFFBEB),
                        shadowColor: Colors.black26,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: const BorderSide(
                            color: Color(0xFFFDE68A),
                            width: 1.5,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.workspace_premium_rounded,
                                    color: Color(0xFFD97706),
                                    size: 24,
                                  ),
                                  const SizedBox(width: 12),
                                  const Expanded(
                                    child: Text(
                                      "Activez votre abonnement premium pour débloquer tous les cours et quiz. Contactez-nous sur WhatsApp.",
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                        height: 1.3,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton(
                                    onPressed: () {
                                      setState(() {
                                        _dismissedBanner = true;
                                      });
                                    },
                                    child: Text(
                                      "Plus tard",
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.success,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 8,
                                      ),
                                      elevation: 0,
                                    ),
                                    onPressed: () {
                                      launchWhatsAppPremiumRequest();
                                    },
                                    icon: const Icon(
                                      Icons.chat_bubble_rounded,
                                      size: 16,
                                    ),
                                    label: const Text(
                                      "Contacter sur WhatsApp",
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          bottomNavigationBar: ValueListenableBuilder<bool>(
            valueListenable: globalIsQuizActive,
            builder: (context, isQuizActive, child) {
              if (isQuizActive) return const SizedBox.shrink();
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.06),
                      blurRadius: 18,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: SizedBox(
                    height: 70,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildTabItem(0, Icons.home_rounded, 'Accueil'),
                        _buildTabItem(1, Icons.menu_book_rounded, 'Cours'),
                        _buildTabItem(2, Icons.quiz_rounded, 'Quiz'),
                        _buildTabItem(3, Icons.emoji_events_rounded, 'Défis'),
                        _buildTabItem(4, Icons.person_rounded, 'Profil'),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildTabItem(int index, IconData icon, String label) {
    final isSelected = _currentIndex == index;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 8),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => _onTabChanged(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFFFFF1C2)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    color: isSelected ? AppColors.primary : AppColors.muted,
                    size: 23,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isSelected ? AppColors.primary : AppColors.muted,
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
}

class HomeHomeScreen extends StatefulWidget {
  const HomeHomeScreen({super.key, required this.onOpenTab});
  final ValueChanged<int> onOpenTab;

  @override
  State<HomeHomeScreen> createState() => _HomeHomeScreenState();
}

class _HomeHomeScreenState extends State<HomeHomeScreen> {
  bool _isSyncing = false;
  bool _checkingUpdates = false;
  bool _updatesAvailable = false;
  late Future<CourseItem?> _recentCourseFuture;
  late Future<Map<String, int>> _dashboardStatsFuture;

  @override
  void initState() {
    super.initState();
    _recentCourseFuture = _findRecentCourse();
    _dashboardStatsFuture = _loadDashboardStats();
    currentSessionUserNotifier.addListener(_refreshDashboard);
    // Lancer la détection optimisée au chargement
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkForUpdates();
    });
  }

  @override
  void dispose() {
    currentSessionUserNotifier.removeListener(_refreshDashboard);
    super.dispose();
  }

  void _refreshDashboard() {
    if (!mounted) return;
    setState(() {
      _recentCourseFuture = _findRecentCourse();
      _dashboardStatsFuture = _loadDashboardStats();
    });
  }

  Future<CourseItem?> _findRecentCourse() async {
    final user = currentSessionUserNotifier.value ?? currentUser;
    final courses = await DatabaseHelper.instance.getLocalCourses();
    CourseItem? bestMatch;
    var bestProgress = 0;

    for (final course in courses) {
      if (course.premiumOnly && !(user?.premium ?? false)) continue;
      if (user != null &&
          !isCourseAccessibleForUser(
            courseCategory: course.category,
            courseFiliere: course.filiere,
            user: user,
          )) {
        continue;
      }

      final progress = await DatabaseHelper.instance
          .getReadingProgressPercentage(course.title, user?.id ?? 'guest');
      if (progress > bestProgress) {
        bestMatch = course;
        bestProgress = progress;
      }
    }

    return bestMatch;
  }

  Future<Map<String, int>> _loadDashboardStats() async {
    final userId =
        currentSessionUserNotifier.value?.id ?? currentUser?.id ?? 'guest';
    final history = await DatabaseHelper.instance.getQuizHistory(userId);
    final readCourses = await DatabaseHelper.instance.getTotalReadCoursesCount(
      userId,
    );
    var score = 0;
    var total = 0;
    for (final result in history) {
      score += result['score'] as int;
      total += result['totalQuestions'] as int;
    }

    return {
      'quizzes': history.length,
      'readCourses': readCourses,
      'successRate': total == 0 ? 0 : (score / total * 100).round(),
    };
  }

  Future<void> _checkForUpdates() async {
    if (!globalIsOnline.value) return;
    setState(() => _checkingUpdates = true);
    try {
      final serverUpdate = await FirebaseService()
          .fetchLastDatabaseUpdateFromServer();
      final syncStatus = await DatabaseHelper.instance.getSyncStatus();
      final localSync = syncStatus['lastSyncTimestamp'] ?? '';
      if (!mounted) return;
      setState(() {
        _updatesAvailable =
            serverUpdate.isNotEmpty && serverUpdate != localSync;
      });
    } catch (e) {
      debugPrint("Erreur lors de la détection des mises à jour : $e");
    } finally {
      if (mounted) setState(() => _checkingUpdates = false);
    }
  }

  void _triggerSync() async {
    if (!globalIsOnline.value) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible de synchroniser : vous êtes hors-ligne.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isSyncing = true);

    try {
      final firebaseService = FirebaseService();
      // Vérifie et synchronise d'abord le rôle Premium à chaud
      await firebaseService.checkAndSyncPremiumStatusInBackground();
      // Lance le téléchargement local des tables associées
      bool success = await firebaseService.synchronizeDataFromServer();

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✨ Catalogue synchronisé et actualisé à chaud !'),
            backgroundColor: AppColors.success,
          ),
        );
        _refreshDashboard();
        await _checkForUpdates();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('La synchronisation n’a pas abouti. Réessayez.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erreur lors de la synchronisation.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  void _handleHeaderMenuAction(String value) {
    switch (value) {
      case 'share':
        _shareApplication();
        break;
      case 'rate':
        _rateApplication();
        break;
      case 'about':
        _showAboutDialog();
        break;
      case 'help':
        _showHelpDialog();
        break;
    }
  }

  Future<void> _shareApplication() async {
    const shareMessage =
        "Jurika — Apprends. Comprends. Réussis.\nApprenez et révisez le droit à votre rythme :\nhttps://play.google.com/store/apps/details?id=ci.droit.jurika";
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: shareMessage,
          subject: "Jurika — Apprends. Comprends. Réussis.",
        ),
      );
    } catch (e) {
      debugPrint('Erreur lors du partage : $e');
      final uri = Uri.parse(
        'https://play.google.com/store/apps/details?id=ci.droit.jurika',
      );
      try {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {}
    }
  }

  Future<void> _rateApplication() async {
    final marketUri = Uri.parse('market://details?id=ci.droit.jurika');
    final webUri = Uri.parse(
      'https://play.google.com/store/apps/details?id=ci.droit.jurika',
    );
    try {
      if (await canLaunchUrl(marketUri)) {
        await launchUrl(marketUri, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(webUri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      try {
        await launchUrl(webUri, mode: LaunchMode.externalApplication);
      } catch (e) {
        debugPrint('Erreur ouverture notation : $e');
      }
    }
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480, maxHeight: 620),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 18,
                  ),
                  decoration: const BoxDecoration(color: AppColors.primary),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.info_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Qui sommes-nous ?',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'À propos de Jurika',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                        ),
                        tooltip: 'Fermer',
                      ),
                    ],
                  ),
                ),
                // Content
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Mission & Intro
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight.withValues(
                              alpha: 0.5,
                            ),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.2),
                            ),
                          ),
                          child: const Text(
                            "Apprends. Comprends. Réussis.\n\n"
                            "Jurika accompagne les personnes qui étudient le droit grâce à des fiches de cours, des quiz et un suivi de leur progression.\n\n"
                            "L'application regroupe vos fiches de cours, vos évaluations corrigées (QCM & QCD) et suit votre progression académique, même sans connexion Internet.",
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.5,
                              color: AppColors.text,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Une méthode de révision ciblée',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          "Étudiez efficacement avec nos outils intégrés. Notre plateforme permet de centraliser et d'organiser les apprentissages pour que chaque session de révision soit synonyme de progression.",
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.4,
                            color: AppColors.muted,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildFeatureCard(
                          icon: Icons.menu_book_rounded,
                          iconColor: AppColors.secondary,
                          title: 'Fiches de Cours',
                          description:
                              'Accédez à des fiches de cours synthétiques et validées, téléchargeables au format PDF pour une lecture hors-ligne.',
                        ),
                        const SizedBox(height: 10),
                        _buildFeatureCard(
                          icon: Icons.quiz_rounded,
                          iconColor: AppColors.purple,
                          title: 'Quiz QCM & QCD',
                          description:
                              "Testez vos connaissances en conditions réelles d'examen avec des questionnaires à choix multiples ou choix doubles (Vrai/Faux).",
                        ),
                        const SizedBox(height: 10),
                        _buildFeatureCard(
                          icon: Icons.insights_rounded,
                          iconColor: AppColors.success,
                          title: 'Progression Analytique',
                          description:
                              'Visualisez en direct vos taux de réussite par matière et suivez votre assiduité pour combler vos lacunes.',
                        ),
                        const SizedBox(height: 10),
                        _buildFeatureCard(
                          icon: Icons.cloud_sync_rounded,
                          iconColor: AppColors.accent,
                          title: 'Sauvegarde & Synchronisation',
                          description:
                              'Grâce à notre intégration Firebase, vos scores sont sauvegardés et synchronisés automatiquement dès que vous retrouvez du réseau.',
                        ),
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.accent.withValues(alpha: 0.45),
                            ),
                          ),
                          child: const Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.favorite_rounded,
                                color: AppColors.accent,
                                size: 20,
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  "Engagés pour votre réussite : Jurika accompagne les étudiants en droit dans l'organisation de leurs révisions et leur progression.",
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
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
                // Bottom actions
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text(
                        "J'ai compris",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.muted,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 18,
                  ),
                  decoration: const BoxDecoration(color: AppColors.primary),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.headset_mic_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Aide & Support',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'Nous sommes à votre écoute',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                        ),
                        tooltip: 'Fermer',
                      ),
                    ],
                  ),
                ),
                // Body
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Une question, une difficulté ou un besoin d'assistance concernant l'application ? Contactez directement notre équipe de support.",
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.45,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 18),
                      // Support contact
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFBFDBFE)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: Color(0xFFDBEAFE),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.support_agent_rounded,
                                color: Color(0xFF2563EB),
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 14),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Support Jurika',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.muted,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Contactez-nous via WhatsApp',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF1D4ED8),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chat_bubble_outline_rounded,
                              color: Color(0xFF2563EB),
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Support Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.of(ctx).pop();
                            supportRequest();
                          },
                          icon: const Icon(Icons.chat_bubble_rounded, size: 20),
                          label: const Text(
                            "Demander de l'aide",
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.success,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  PopupMenuItem<String> _buildMenuItem({
    required String value,
    required IconData icon,
    required Color iconColor,
    required String title,
  }) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShortcut({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
            child: Column(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: color, size: 23),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppUser?>(
      valueListenable: currentSessionUserNotifier,
      builder: (context, liveUser, _) {
        final user =
            liveUser ??
            currentUser ??
            AppUser(
              name: 'Étudiant',
              email: '',
              level: 'Licence 1',
              filiere: 'Droit général',
              premium: false,
              isActive: true,
            );

        return Scaffold(
          backgroundColor: AppColors.background,
          body: ValueListenableBuilder<bool>(
            valueListenable: globalIsOnline,
            builder: (context, isOnline, _) {
              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  20,
                  MediaQuery.of(context).padding.top + 10,
                  20,
                  24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Image.asset(
                            'assets/branding/jurika-mark.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Bonjour, ${user.name.split(' ').first}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${user.level} ? ${user.filiere}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuButton<String>(
                          tooltip: "Plus d’options",
                          icon: const Icon(Icons.more_horiz_rounded),
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          onSelected: _handleHeaderMenuAction,
                          itemBuilder: (context) => [
                            _buildMenuItem(
                              value: 'share',
                              icon: Icons.share_rounded,
                              iconColor: AppColors.secondary,
                              title: "Partager l’application",
                            ),
                            _buildMenuItem(
                              value: 'rate',
                              icon: Icons.star_rounded,
                              iconColor: AppColors.accent,
                              title: "Noter l’application",
                            ),
                            _buildMenuItem(
                              value: 'about',
                              icon: Icons.info_outline_rounded,
                              iconColor: AppColors.purple,
                              title: 'Qui sommes-nous',
                            ),
                            _buildMenuItem(
                              value: 'help',
                              icon: Icons.help_outline_rounded,
                              iconColor: AppColors.success,
                              title: 'Aide',
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Icon(
                          isOnline
                              ? Icons.wifi_rounded
                              : Icons.wifi_off_rounded,
                          color: isOnline ? AppColors.success : AppColors.muted,
                          size: 17,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          isOnline ? 'En ligne' : 'Hors ligne',
                          style: TextStyle(
                            color: isOnline
                                ? AppColors.success
                                : AppColors.muted,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (user.premium) ...[
                          const SizedBox(width: 10),
                          const Icon(
                            Icons.workspace_premium_rounded,
                            color: AppColors.accent,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            'Premium',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 20),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(26),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'OBJECTIF DU JOUR',
                            style: TextStyle(
                              color: Color(0xFFD8E0F5),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.7,
                            ),
                          ),
                          const SizedBox(height: 7),
                          const Text(
                            'Un pas de plus vers ta réussite.',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 16),
                          FutureBuilder<Map<String, int>>(
                            future: _dashboardStatsFuture,
                            builder: (context, snapshot) {
                              final stats = snapshot.data;
                              final quizCount = stats?['quizzes'];
                              final readCount = stats?['readCourses'];
                              final successRate = stats?['successRate'];
                              return Row(
                                children: [
                                  _buildObjectiveStat(
                                    quizCount?.toString() ?? '--',
                                    'quiz faits',
                                  ),
                                  _buildObjectiveStat(
                                    readCount?.toString() ?? '--',
                                    'fiches lues',
                                  ),
                                  _buildObjectiveStat(
                                    successRate == null
                                        ? '--'
                                        : '$successRate%',
                                    'réussite',
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        _buildShortcut(
                          icon: Icons.menu_book_rounded,
                          label: 'Cours',
                          color: AppColors.secondary,
                          onTap: () => widget.onOpenTab(1),
                        ),
                        const SizedBox(width: 10),
                        _buildShortcut(
                          icon: Icons.quiz_rounded,
                          label: 'Quiz',
                          color: AppColors.accent,
                          onTap: () => widget.onOpenTab(2),
                        ),
                        const SizedBox(width: 10),
                        _buildShortcut(
                          icon: Icons.emoji_events_rounded,
                          label: 'Defis',
                          color: AppColors.purple,
                          onTap: () => widget.onOpenTab(3),
                        ),
                        const SizedBox(width: 10),
                        _buildShortcut(
                          icon: Icons.person_rounded,
                          label: 'Profil',
                          color: AppColors.success,
                          onTap: () => widget.onOpenTab(4),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Reprendre où tu en étais',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FutureBuilder<CourseItem?>(
                      future: _recentCourseFuture,
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return _buildHomeMessage(
                            'Impossible de charger votre dernière fiche.',
                            Icons.error_outline_rounded,
                          );
                        }

                        final course = snapshot.data;
                        if (course == null) {
                          return _buildNoRecentCourseCard();
                        }

                        return _buildRecentCourseCard(course);
                      },
                    ),
                    const SizedBox(height: 24),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.purple,
                        borderRadius: BorderRadius.circular(26),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.emoji_events_rounded,
                                color: Color(0xFFFFE08A),
                                size: 22,
                              ),
                              SizedBox(width: 9),
                              Text(
                                'DÉFIS',
                                style: TextStyle(
                                  color: Color(0xFFFFE08A),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.7,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Bientôt, révise en duel.',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            'Découvre l’arène et ses prochaines fonctionnalités.',
                            style: TextStyle(
                              color: Color(0xFFE9DFFF),
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () => widget.onOpenTab(3),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.purple,
                                backgroundColor: Colors.white,
                                side: BorderSide.none,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                              child: const Text('Découvrir l’arène'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Synchronisation',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryLight,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: const Icon(
                                    Icons.cloud_sync_rounded,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    isOnline
                                        ? 'Vos cours et quiz restent ? jour.'
                                        : 'Connectez-vous pour synchroniser vos données.',
                                    style: const TextStyle(
                                      color: AppColors.text,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      height: 1.35,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if (_checkingUpdates)
                              const Row(
                                children: [
                                  SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                  SizedBox(width: 9),
                                  Text(
                                    'Vérification des mises à jour…',
                                    style: TextStyle(
                                      color: AppColors.muted,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              )
                            else
                              Row(
                                children: [
                                  Icon(
                                    _updatesAvailable
                                        ? Icons.system_update_alt_rounded
                                        : Icons.check_circle_outline_rounded,
                                    color: _updatesAvailable
                                        ? AppColors.accent
                                        : AppColors.success,
                                    size: 17,
                                  ),
                                  const SizedBox(width: 7),
                                  Expanded(
                                    child: Text(
                                      _updatesAvailable
                                          ? 'Des mises ? jour sont disponibles.'
                                          : 'Vérifiez les mises à jour du catalogue.',
                                      style: const TextStyle(
                                        color: AppColors.muted,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: _isSyncing
                                  ? const Center(
                                      child: Padding(
                                        padding: EdgeInsets.all(10),
                                        child: CircularProgressIndicator(),
                                      ),
                                    )
                                  : ElevatedButton.icon(
                                      onPressed: _triggerSync,
                                      icon: const Icon(
                                        Icons.sync_rounded,
                                        size: 20,
                                      ),
                                      label: const Text('Synchroniser'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.accent,
                                        foregroundColor: AppColors.primary,
                                        elevation: 0,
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
          ),
        );
      },
    );
  }

  Widget _buildObjectiveStat(String value, String label) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFFD8E0F5), fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildNoRecentCourseCard() {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: AppColors.secondary,
              ),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Text(
                'Choisis une fiche pour commencer tes révisions.',
                style: TextStyle(
                  color: AppColors.text,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            IconButton(
              onPressed: () => widget.onOpenTab(1),
              icon: const Icon(
                Icons.arrow_forward_rounded,
                color: AppColors.primary,
              ),
              tooltip: 'Parcourir les cours',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeMessage(String message, IconData icon) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Icon(icon, color: AppColors.muted),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: AppColors.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentCourseCard(CourseItem course) {
    return FutureBuilder<int>(
      future: DatabaseHelper.instance.getReadingProgressPercentage(
        course.title,
        currentSessionUserNotifier.value?.id ?? currentUser?.id ?? 'guest',
      ),
      builder: (context, snapshot) {
        final progress = snapshot.data ?? 0;
        return Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.menu_book_rounded,
                        color: AppColors.secondary,
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            course.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${course.category} ? ${course.filiere}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: progress / 100,
                              minHeight: 6,
                              backgroundColor: AppColors.border,
                              color: AppColors.success,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(
                          builder: (_) => CourseDetailsScreen(course: course),
                        ),
                      );
                      _refreshDashboard();
                    },
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Continuer'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
