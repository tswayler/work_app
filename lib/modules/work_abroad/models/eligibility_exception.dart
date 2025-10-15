class EligibilityException implements Exception {
  final String title;
  final String message;
  final List<String> bullets;

  EligibilityException({
    this.title = 'Not eligible',
    required this.message,
    this.bullets = const <String>[],
  });

  @override
  String toString() => '$title: $message'
      '${bullets.isNotEmpty ? '\n' + bullets.join('\n') : ''}';
}
