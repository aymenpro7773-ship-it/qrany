enum WordMatchStatus { pending, correct, incorrect }

class WordEvaluation {
  final String originalWord;
  final WordMatchStatus status;

  const WordEvaluation(this.originalWord, this.status);
}

class RecitationEvaluation {
  final List<WordEvaluation> words;
  final int correctCount;
  final int totalWords;
  final String? nextExpectedWord;
  final bool isCompleted;

  const RecitationEvaluation({
    required this.words,
    required this.correctCount,
    required this.totalWords,
    required this.nextExpectedWord,
    required this.isCompleted,
  });

  double get accuracy => totalWords == 0 ? 0 : correctCount / totalWords;
}

class ArabicQuranMatcher {
  static final RegExp _diacriticsAndMarks = RegExp(
    r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640\u06DD\u06DE\u06E9]',
  );

  static String normalize(String input) {
    var s = input.replaceAll(_diacriticsAndMarks, '');
    s = s
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ٱ', 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي');
    s = s.replaceAll(RegExp(r'[^\u0621-\u064A\s]'), ' ');
    return s.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static int _levenshtein(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;

    final dp =
        List.generate(a.length + 1, (_) => List<int>.filled(b.length + 1, 0));
    for (int i = 0; i <= a.length; i++) dp[i][0] = i;
    for (int j = 0; j <= b.length; j++) dp[0][j] = j;

    for (int i = 1; i <= a.length; i++) {
      for (int j = 1; j <= b.length; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        dp[i][j] = [
          dp[i - 1][j] + 1,
          dp[i][j - 1] + 1,
          dp[i - 1][j - 1] + cost,
        ].reduce((x, y) => x < y ? x : y);
      }
    }
    return dp[a.length][b.length];
  }

  static bool _wordsMatch(String expectedNorm, String spokenNorm) {
    if (expectedNorm == spokenNorm) return true;
    if (expectedNorm.isEmpty || spokenNorm.isEmpty) return false;
    final dist = _levenshtein(expectedNorm, spokenNorm);
    final maxLen = expectedNorm.length > spokenNorm.length
        ? expectedNorm.length
        : spokenNorm.length;
    if (maxLen <= 3) return dist <= 1;
    return (1.0 - (dist / maxLen)) >= 0.70;
  }

  static RecitationEvaluation evaluate(String targetText, String spokenText) {
    final rawTokens = targetText.split(RegExp(r'\s+')).toList();
    final spokenWords = normalize(spokenText)
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();

    final evaluations = <WordEvaluation>[];
    int spokenIdx = 0;
    int correctCount = 0;
    int countableWords = 0;
    String? nextExpected;

    for (final raw in rawTokens) {
      final expNorm = normalize(raw);
      if (expNorm.isEmpty) {
        evaluations.add(WordEvaluation(raw, WordMatchStatus.correct));
        continue;
      }
      countableWords++;

      if (spokenIdx >= spokenWords.length) {
        nextExpected ??= raw;
        evaluations.add(WordEvaluation(raw, WordMatchStatus.pending));
        continue;
      }

      bool matched = false;
      for (int look = 0;
          look < 4 && (spokenIdx + look) < spokenWords.length;
          look++) {
        if (_wordsMatch(expNorm, spokenWords[spokenIdx + look])) {
          matched = true;
          spokenIdx = spokenIdx + look + 1;
          break;
        }
      }

      if (matched) {
        correctCount++;
        evaluations.add(WordEvaluation(raw, WordMatchStatus.correct));
      } else {
        nextExpected ??= raw;
        evaluations.add(WordEvaluation(raw, WordMatchStatus.incorrect));
        spokenIdx++;
      }
    }

    return RecitationEvaluation(
      words: evaluations,
      correctCount: correctCount,
      totalWords: countableWords,
      nextExpectedWord: nextExpected,
      isCompleted: countableWords > 0 && correctCount >= countableWords,
    );
  }
}
