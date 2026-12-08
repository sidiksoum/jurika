import 'dart:async';

import 'package:flutter/material.dart';
import 'package:jurika/core/constants/app_colors.dart';
import 'package:jurika/core/services/database_helper.dart';
import 'package:jurika/core/utils/youtube_video_utils.dart';
import 'package:jurika/features/quiz/presentation/pages/quiz_screen.dart';
import 'package:jurika/features/quiz/presentation/widgets/selecting_subject_view.dart';
import 'package:jurika/features/shared/data/sample_data.dart';
import 'package:jurika/features/shared/presentation/widgets/rich_content_display.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class CourseDetailsScreen extends StatefulWidget {
  const CourseDetailsScreen({super.key, required this.course});

  final CourseItem course;

  @override
  State<CourseDetailsScreen> createState() => _CourseDetailsScreenState();
}

class _CourseDetailsScreenState extends State<CourseDetailsScreen>
    with SingleTickerProviderStateMixin {
  late final Future<List<QuizQuestion>> _quizQuestionsFuture;
  late final TabController _tabController;
  DateTime? _summaryStartedAt;
  int _summarySeconds = 0;
  Timer? _timer;
  int _elapsedSeconds = 0;
  int _selectedVideoIndex = 0;
  int? _playingVideoIndex;
  YoutubePlayerController? _youtubeController;

  @override
  void initState() {
    super.initState();
    _quizQuestionsFuture = DatabaseHelper.instance.getLocalQuizQuestions();
    _tabController = TabController(length: 3, vsync: this)
      ..addListener(_handleTabChange);
    _summaryStartedAt = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_tabController.index != 0 || _summaryStartedAt == null) return;
      setState(() {
        _elapsedSeconds =
            _summarySeconds +
            DateTime.now().difference(_summaryStartedAt!).inSeconds;
      });
    });
  }

  void _handleTabChange() {
    if (_tabController.indexIsChanging) return;
    final now = DateTime.now();
    if (_summaryStartedAt != null) {
      _summarySeconds += now.difference(_summaryStartedAt!).inSeconds;
      _summaryStartedAt = null;
    }
    if (_tabController.index == 0) _summaryStartedAt = now;
    if (_tabController.index != 1) {
      unawaited(_youtubeController?.pauseVideo());
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    if (_summaryStartedAt != null) {
      _summarySeconds += DateTime.now()
          .difference(_summaryStartedAt!)
          .inSeconds;
    }
    final elapsedSeconds = _summarySeconds;
    unawaited(_youtubeController?.close());
    _tabController
      ..removeListener(_handleTabChange)
      ..dispose();
    if (elapsedSeconds > 0) {
      DatabaseHelper.instance
          .addReadingTime(
            widget.course.title,
            elapsedSeconds,
            currentSessionUserNotifier.value?.id ?? currentUser?.id ?? 'guest',
          )
          .then((_) {
            currentSessionUserNotifier.value =
                currentUser ?? currentSessionUserNotifier.value;
          });
    }
    super.dispose();
  }

  String _formatDuration(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final minutesText = minutes.toString().padLeft(2, '0');
    final secondsText = seconds.toString().padLeft(2, '0');

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:$minutesText:$secondsText';
    }
    return '$minutesText:$secondsText';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E9F1),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicator: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  dividerColor: Colors.transparent,
                  labelColor: AppColors.primary,
                  unselectedLabelColor: AppColors.muted,
                  labelStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                  tabs: const [
                    Tab(text: 'Résumé'),
                    Tab(text: 'Vidéo'),
                    Tab(text: 'Quiz'),
                  ],
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildSummaryTab(context),
                  _buildVideoTab(context),
                  _buildQuizTab(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 20, 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back_rounded),
            color: AppColors.primary,
            tooltip: 'Retour',
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.course.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.course.category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.muted, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryTab(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'FICHE DE RÉVISION',
                style: TextStyle(
                  color: Color(0xFFFFD466),
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Résumé du cours',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.timer_outlined,
                    color: Color(0xFFD8E0F5),
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _formatDuration(_elapsedSeconds),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: RichContentDisplay(
              content: widget.course.summary,
              baseTextStyle: const TextStyle(
                fontSize: 15,
                height: 1.65,
                color: AppColors.text,
              ),
              padding: EdgeInsets.zero,
            ),
          ),
        ),
        const SizedBox(height: 14),
        ValueListenableBuilder<bool>(
          valueListenable: globalIsOnline,
          builder: (context, isOnline, _) {
            return Card(
              margin: EdgeInsets.zero,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                leading: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.picture_as_pdf_rounded,
                    color: isOnline ? AppColors.primary : AppColors.muted,
                  ),
                ),
                title: const Text(
                  'Support complet PDF',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  isOnline ? 'Ouvrir le support du cours' : 'Connexion requise',
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
                trailing: const Icon(Icons.open_in_new_rounded, size: 19),
                onTap: isOnline ? () => _openCoursePdf(context) : null,
              ),
            );
          },
        ),
        const SizedBox(height: 18),
        ElevatedButton(
          onPressed: () => _tabController.animateTo(2),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.accent,
            foregroundColor: AppColors.primary,
          ),
          child: const Text('Tester mes connaissances'),
        ),
      ],
    );
  }

  Future<void> _openCoursePdf(BuildContext context) async {
    try {
      final opened = await launchUrl(
        Uri.parse(widget.course.driveLink),
        mode: LaunchMode.externalApplication,
      );
      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d’ouvrir le lien Drive.')),
        );
      }
    } catch (error) {
      debugPrint('Erreur lors de l’ouverture du PDF : $error');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d’ouvrir le lien Drive.')),
        );
      }
    }
  }

  Widget _buildVideoTab(BuildContext context) {
    final videos = widget.course.videos;
    final selectedVideo = videos.isEmpty ? null : videos[_selectedVideoIndex];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        _buildVideoPlayerSurface(selectedVideo, _selectedVideoIndex),
        const SizedBox(height: 22),
        const Text(
          'Vidéos du cours',
          style: TextStyle(
            color: AppColors.primary,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            '${videos.length} vidéo${videos.length == 1 ? '' : 's'} disponibles',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 10),
        ...videos.asMap().entries.map(
          (entry) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              margin: EdgeInsets.zero,
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => _playVideo(entry.key, entry.value),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          width: 82,
                          height: 58,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              _buildVideoThumbnail(
                                extractYoutubeVideoId(entry.value.youtubeUrl),
                              ),
                              const ColoredBox(color: Colors.black26),
                              const Center(
                                child: Icon(
                                  Icons.play_circle_fill_rounded,
                                  color: Colors.white,
                                  size: 30,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          entry.value.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.text,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        entry.value.duration,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        ElevatedButton.icon(
          onPressed: () => _tabController.animateTo(2),
          icon: const Icon(Icons.quiz_rounded),
          label: const Text('Voir les sujets du quiz'),
        ),
      ],
    );
  }

  Widget _buildVideoPlayerSurface(CourseVideo? video, int index) {
    if (video == null) return _buildEmptyVideoState();

    final controller = _youtubeController;
    if (_playingVideoIndex == index && controller != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: YoutubePlayer(controller: controller),
      );
    }

    final videoId = extractYoutubeVideoId(video.youtubeUrl);
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _buildVideoThumbnail(videoId),
            const ColoredBox(color: Colors.black26),
            Center(
              child: Material(
                color: AppColors.accent,
                shape: const CircleBorder(),
                child: IconButton(
                  onPressed: () => _playVideo(index, video),
                  tooltip: 'Lire ${video.title}',
                  icon: const Icon(
                    Icons.play_arrow_rounded,
                    color: AppColors.primary,
                    size: 38,
                  ),
                  padding: const EdgeInsets.all(13),
                  constraints: const BoxConstraints(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyVideoState() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE5E9F1)),
      ),
      child: const Column(
        children: [
          Icon(Icons.video_library_outlined, color: AppColors.muted, size: 42),
          SizedBox(height: 12),
          Text(
            'Aucune vidéo pour le moment',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Les vidéos ajoutées à ce cours apparaîtront ici après synchronisation.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted, fontSize: 13, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoThumbnail(String? videoId) {
    if (videoId == null) return _buildVideoThumbnailFallback();

    return Image.network(
      'https://i.ytimg.com/vi/$videoId/hqdefault.jpg',
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const ColoredBox(
          color: AppColors.primaryLight,
          child: Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) =>
          _buildVideoThumbnailFallback(),
    );
  }

  Widget _buildVideoThumbnailFallback() {
    return const ColoredBox(
      color: AppColors.primaryLight,
      child: Center(
        child: Icon(
          Icons.ondemand_video_rounded,
          color: AppColors.primary,
          size: 42,
        ),
      ),
    );
  }

  Future<void> _playVideo(int index, CourseVideo video) async {
    if (!globalIsOnline.value) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Une connexion Internet est nécessaire pour lire cette vidéo.',
          ),
        ),
      );
      return;
    }

    final videoId = extractYoutubeVideoId(video.youtubeUrl);
    if (videoId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Le lien YouTube de cette vidéo est invalide.'),
        ),
      );
      return;
    }

    final existingController = _youtubeController;
    if (existingController != null) {
      setState(() {
        _selectedVideoIndex = index;
        _playingVideoIndex = index;
      });
      try {
        await existingController.loadVideoById(videoId: videoId);
      } catch (error) {
        debugPrint('Erreur lors du chargement de la vidéo YouTube : $error');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Impossible de charger cette vidéo YouTube.'),
            ),
          );
        }
      }
      return;
    }

    final controller = YoutubePlayerController.fromVideoId(
      videoId: videoId,
      autoPlay: true,
      params: const YoutubePlayerParams(interfaceLanguage: 'fr'),
    );
    setState(() {
      _youtubeController = controller;
      _selectedVideoIndex = index;
      _playingVideoIndex = index;
    });
  }

  Widget _buildQuizTab(BuildContext context) {
    return FutureBuilder<List<QuizQuestion>>(
      future: _quizQuestionsFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Impossible de charger les sujets de quiz.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted),
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final courseQuestions = snapshot.data!
            .where(
              (question) =>
                  question.courseTitle.trim().toLowerCase() ==
                  widget.course.title.trim().toLowerCase(),
            )
            .toList();

        return SelectingSubjectView(
          embedded: true,
          selectedCourse: widget.course,
          allLocalQuestions: courseQuestions,
          fallbackQuestions: courseQuestions,
          onBackPressed: () => _tabController.animateTo(0),
          onSubjectSelected: (course, level, _) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => QuizScreen(
                  initialCourse: course,
                  initialSubjectLevel: level,
                  allowPop: true,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
