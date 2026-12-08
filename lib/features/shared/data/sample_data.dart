import 'dart:convert';

import 'package:flutter/material.dart';
import '../../../core/utils/quiz_answer_utils.dart';

class CourseVideo {
  const CourseVideo({
    required this.title,
    required this.youtubeUrl,
    required this.duration,
  });

  final String title;
  final String youtubeUrl;
  final String duration;

  factory CourseVideo.fromMap(Map<dynamic, dynamic> map) {
    return CourseVideo(
      title: (map['title'] ?? '').toString().trim(),
      youtubeUrl: (map['youtubeUrl'] ?? '').toString().trim(),
      duration: (map['duration'] ?? '').toString().trim(),
    );
  }

  Map<String, String> toMap() => {
    'title': title,
    'youtubeUrl': youtubeUrl,
    'duration': duration,
  };

  static List<CourseVideo> parseList(Object? value) {
    if (value == null || value == '') return const [];

    final decoded = value is String ? jsonDecode(value) : value;
    if (decoded is! List) {
      throw const FormatException('Course videos must be a list.');
    }
    if (decoded.length > 5) {
      throw const FormatException(
        'A course cannot contain more than five videos.',
      );
    }

    return decoded
        .map((item) {
          if (item is! Map) {
            throw const FormatException('Each course video must be an object.');
          }

          final video = CourseVideo.fromMap(item);
          if (video.title.isEmpty ||
              video.youtubeUrl.isEmpty ||
              video.duration.isEmpty) {
            throw const FormatException('Course video fields cannot be empty.');
          }
          return video;
        })
        .toList(growable: false);
  }
}

class CourseItem {
  CourseItem({
    required this.title,
    required this.category,
    required this.filiere,
    required this.summary,
    required this.driveLink,
    required this.premiumOnly,
    this.videos = const [],
  });

  String title;
  String category;
  String summary;
  String filiere;
  String driveLink;
  bool premiumOnly;
  final List<CourseVideo> videos;
}

class QuizQuestion {
  QuizQuestion({
    required this.id,
    required this.prompt,
    required this.courseTitle,
    required this.subjectLevel,
    required this.subjectTitle,
    required this.type,
    required this.options,
    required this.correctAnswer,
    required this.explanation,
    List<String>? correctAnswers,
  }) : correctAnswers =
           correctAnswers ?? parseQuizAnswers(correctAnswer, options);

  String id;
  String prompt;
  String courseTitle;
  String subjectLevel;
  String subjectTitle;
  String type;
  List<String> options;
  String correctAnswer;
  List<String> correctAnswers;
  String explanation;
}

class UserProgressItem {
  UserProgressItem({
    required this.label,
    required this.value,
    required this.subtitle,
  });

  final String label;
  final double value;
  final String subtitle;
}

class AppUser {
  AppUser({
    this.id = 'guest',
    required this.name,
    required this.email,
    required this.level,
    required this.filiere,
    required this.premium,
    required this.isActive,
    this.country = 'Côte d\'Ivoire',
    this.antenne = 'Antenne Bouaké',
  });

  String id;
  String name;
  String email;
  String level;
  String filiere;
  String country;
  String antenne;
  bool premium;
  bool isActive;
}

final ValueNotifier<bool> globalIsOnline = ValueNotifier<bool>(true);
final ValueNotifier<bool> globalIsQuizActive = ValueNotifier<bool>(false);
final ValueNotifier<AppUser?> currentSessionUserNotifier =
    ValueNotifier<AppUser?>(null);

AppUser? currentUser;

String _normalizeStr(String s) {
  return s
      .trim()
      .toLowerCase()
      .replaceAll(' ', '')
      .replaceAll('-', '')
      .replaceAll('_', '');
}

bool _isL1Category(String cat) {
  final c = _normalizeStr(cat);
  return c.contains('licence1') ||
      c == 'l1' ||
      c.contains('l1') ||
      c.contains('tronccommun') ||
      c == '1';
}

bool _isL2Category(String cat) {
  final c = _normalizeStr(cat);
  return (c.contains('licence2') ||
          c == 'l2' ||
          c.contains('l2') ||
          c == '2') &&
      !_isL1Category(cat);
}

bool _isL3Category(String cat) {
  final c = _normalizeStr(cat);
  return (c.contains('licence3') ||
          c == 'l3' ||
          c.contains('l3') ||
          c == '3') &&
      !_isL1Category(cat) &&
      !_isL2Category(cat);
}

bool _isL3User(String userLevel) {
  final ul = _normalizeStr(userLevel);
  return ul.contains('licence3') || ul.contains('l3') || ul == '3';
}

bool _isL2User(String userLevel) {
  final ul = _normalizeStr(userLevel);
  return (ul.contains('licence2') || ul.contains('l2') || ul == '2') &&
      !_isL3User(userLevel);
}

bool _isL1User(String userLevel) {
  final ul = _normalizeStr(userLevel);
  return (ul.contains('licence1') || ul.contains('l1') || ul == '1') &&
      !_isL3User(userLevel) &&
      !_isL2User(userLevel);
}

bool _filiereMatches(String courseFiliere, String userFiliere) {
  final cf = _normalizeStr(courseFiliere);
  final uf = _normalizeStr(userFiliere);
  if (cf.isEmpty ||
      cf == 'tous' ||
      cf == 'tout' ||
      cf == 'tronccommun' ||
      cf == 'commun') {
    return true;
  }
  return uf.isNotEmpty && (uf.contains(cf) || cf.contains(uf));
}

bool isL3User(String? userLevel) {
  if (userLevel == null) return false;
  return _isL3User(userLevel);
}

bool isL2User(String? userLevel) {
  if (userLevel == null) return false;
  return _isL2User(userLevel);
}

bool isL1User(String? userLevel) {
  if (userLevel == null) return false;
  return _isL1User(userLevel);
}

bool isCourseMatchingLevelCategory(String courseCategory, String levelName) {
  if (levelName == 'Licence 1') return _isL1Category(courseCategory);
  if (levelName == 'Licence 2') return _isL2Category(courseCategory);
  if (levelName == 'Licence 3') return _isL3Category(courseCategory);
  return _normalizeStr(courseCategory) == _normalizeStr(levelName);
}

/// Grants access to courses up to the user's academic level and study domain.
bool isCourseAccessibleForUser({
  required String courseCategory,
  required String courseFiliere,
  required AppUser user,
}) {
  final userLevel = user.level;

  final matchesLevel = _isL3User(userLevel)
      ? _isL1Category(courseCategory) ||
            _isL2Category(courseCategory) ||
            _isL3Category(courseCategory) ||
            _normalizeStr(courseCategory) == _normalizeStr(userLevel)
      : _isL2User(userLevel)
      ? _isL2Category(courseCategory)
      : _isL1User(userLevel)
      ? _isL1Category(courseCategory)
      : _normalizeStr(courseCategory) == _normalizeStr(userLevel);

  return matchesLevel && _filiereMatches(courseFiliere, user.filiere);
}

List<UserProgressItem> getSampleProgressItems() {
  return [
    UserProgressItem(
      label: 'Quiz Validés',
      value: 0.0,
      subtitle: 'Entraînez-vous pour faire grimper votre score',
    ),
    UserProgressItem(
      label: 'Fiches de Cours lues',
      value: 0.0,
      subtitle: 'Aucune fiche lue pour le moment',
    ),
    UserProgressItem(
      label: 'Séances de révision hebdomadaires',
      value: 0.15,
      subtitle: '1 jour actif cette semaine',
    ),
  ];
}
