/// Levenshtein edit distance, used to self-correct typos in topic search
/// (Lecture 2: "Self-correct - guess correct action & do it").
int editDistance(String a, String b) {
  if (a == b) return 0;
  if (a.isEmpty) return b.length;
  if (b.isEmpty) return a.length;
  var prev = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final cur = List<int>.filled(b.length + 1, 0);
    cur[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      cur[j] = [prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + cost].reduce((x, y) => x < y ? x : y);
    }
    prev = cur;
  }
  return prev[b.length];
}

/// Returns the closest vocabulary word if it is "close enough" to [query], otherwise null.
String? bestCorrection(String query, Iterable<String> vocabulary) {
  final q = query.toLowerCase().trim();
  if (q.length < 3) return null;
  String? best;
  var bestDist = 1 << 30;
  for (final w in vocabulary) {
    // compare against the word prefix of the same length so partial typing also works
    final target = w.length > q.length + 2 ? w.substring(0, q.length) : w;
    final d = editDistance(q, target);
    if (d < bestDist) {
      bestDist = d;
      best = w;
    }
  }
  final allowed = q.length <= 5 ? 1 : (q.length / 4).ceil();
  return bestDist <= allowed ? best : null;
}
