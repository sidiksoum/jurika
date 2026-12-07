import 'package:flutter_test/flutter_test.dart';
import 'package:jurika/core/utils/quiz_answer_utils.dart';

void main() {
  group('parseQuizAnswers', () {
    const options = ['Option A', 'Option B', 'Option C'];

    test('parses comma- and semicolon-separated legacy answers', () {
      expect(parseQuizAnswers('Option A, Option C', options), [
        'Option A',
        'Option C',
      ]);
      expect(parseQuizAnswers('Option A; Option C', options), [
        'Option A',
        'Option C',
      ]);
    });

    test('preserves delimiters that are part of an option label', () {
      const optionsWithComma = [
        'Tension artérielle, fréquence cardiaque',
        'Autre',
      ];
      expect(
        parseQuizAnswers(
          'Tension artérielle, fréquence cardiaque, Autre',
          optionsWithComma,
        ),
        optionsWithComma,
      );
      expect(
        parseQuizAnswers(
          'Tension artérielle, fréquence cardiaque',
          optionsWithComma,
        ),
        [optionsWithComma.first],
      );
    });

    test('uses the canonical list when available', () {
      expect(
        parseQuizAnswers(
          'legacy value',
          options,
          canonicalAnswers: ['Option B'],
        ),
        ['Option B'],
      );
    });
  });

  group('areQuizAnswersEqual', () {
    test('compares multiple answers independent of selection order', () {
      expect(
        areQuizAnswersEqual(['Option B', 'Option A'], ['Option A', 'Option B']),
        isTrue,
      );
      expect(
        areQuizAnswersEqual(['Option A'], ['Option A', 'Option B']),
        isFalse,
      );
      expect(areQuizAnswersEqual(null, ['Option A']), isFalse);
    });
  });
}
