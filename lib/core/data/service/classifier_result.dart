class ClassifierResult {
  final String label;
  final double score;

  ClassifierResult(this.label, this.score);

  @override
  String toString() {
    return '$label - $score';
  }
}
