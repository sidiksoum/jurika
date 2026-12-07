List<String> parseQuizAnswers(
  String serializedAnswers,
  List<String> options, {
  Object? canonicalAnswers,
}) {
  if (canonicalAnswers is List) {
    return canonicalAnswers
        .whereType<String>()
        .map((answer) => answer.trim())
        .where((answer) => answer.isNotEmpty)
        .toSet()
        .toList();
  }

  final source = serializedAnswers.trim();
  if (source.isEmpty) return [];

  final candidates =
      options
          .map((option) => option.trim())
          .where((option) => option.isNotEmpty)
          .toSet()
          .toList()
        ..sort((a, b) => b.length.compareTo(a.length));

  List<String>? parseRemaining(String remaining, List<String> selected) {
    for (final option in candidates) {
      if (selected.contains(option) || !remaining.startsWith(option)) continue;

      final rest = remaining.substring(option.length);
      if (rest.isEmpty) return [...selected, option];

      final separator = RegExp(r'^\s*[,;]\s*').firstMatch(rest);
      if (separator == null) continue;

      final parsed = parseRemaining(rest.substring(separator.end), [
        ...selected,
        option,
      ]);
      if (parsed != null) return parsed;
    }
    return null;
  }

  return parseRemaining(source, []) ??
      source
          .split(RegExp(r'[,;]'))
          .map((answer) => answer.trim())
          .where((answer) => answer.isNotEmpty)
          .toList();
}

bool areQuizAnswersEqual(Iterable<String>? selected, Iterable<String> correct) {
  if (selected == null) return false;
  final selectedSet = selected.toSet();
  final correctSet = correct.toSet();
  return selectedSet.length == selected.length &&
      correctSet.length == correct.length &&
      selectedSet.length == correctSet.length &&
      selectedSet.containsAll(correctSet);
}
