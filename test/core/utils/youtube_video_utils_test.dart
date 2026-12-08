import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:jurika/core/utils/youtube_video_utils.dart';
import 'package:jurika/features/shared/data/sample_data.dart';

void main() {
  group('extractYoutubeVideoId', () {
    const videoId = 'dQw4w9WgXcQ';

    test('extracts ids from standard, short, shorts and embed URLs', () {
      expect(
        extractYoutubeVideoId('https://www.youtube.com/watch?v=$videoId&t=4s'),
        videoId,
      );
      expect(extractYoutubeVideoId('https://youtu.be/$videoId'), videoId);
      expect(
        extractYoutubeVideoId('https://m.youtube.com/shorts/$videoId'),
        videoId,
      );
      expect(
        extractYoutubeVideoId('https://youtube.com/embed/$videoId'),
        videoId,
      );
    });

    test('rejects non-YouTube hosts and malformed ids', () {
      expect(
        extractYoutubeVideoId('https://example.com/watch?v=$videoId'),
        isNull,
      );
      expect(extractYoutubeVideoId('https://youtu.be/invalid'), isNull);
      expect(extractYoutubeVideoId('javascript:alert(1)'), isNull);
    });
  });

  group('CourseVideo.parseList', () {
    const video = {
      'title': 'Introduction au droit',
      'youtubeUrl': 'https://youtu.be/dQw4w9WgXcQ',
      'duration': '08:35',
    };

    test(
      'supports courses with no videos and parses Firestore/SQLite data',
      () {
        expect(CourseVideo.parseList(null), isEmpty);
        expect(CourseVideo.parseList('[]'), isEmpty);
        expect(
          CourseVideo.parseList([video]).single.title,
          'Introduction au droit',
        );
        expect(
          CourseVideo.parseList(jsonEncode([video])).single.duration,
          '08:35',
        );
      },
    );

    test('rejects incomplete entries and more than five videos', () {
      expect(
        () => CourseVideo.parseList([
          {'title': 'Introduction au droit'},
        ]),
        throwsFormatException,
      );
      expect(
        () => CourseVideo.parseList(List.filled(6, video)),
        throwsFormatException,
      );
    });
  });
}
