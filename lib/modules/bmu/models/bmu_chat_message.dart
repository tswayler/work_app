class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  /// Optional quick reply options (only used for bot messages)
  final List<String>? options;

  ChatMessage({
    required this.text,
    required this.isUser,
    DateTime? timestamp,
    this.options,
  }) : timestamp = timestamp ?? DateTime.now();

  ChatMessage copyWith({
    String? text,
    bool? isUser,
    DateTime? timestamp,
    List<String>? options,
  }) {
    return ChatMessage(
      text: text ?? this.text,
      isUser: isUser ?? this.isUser,
      timestamp: timestamp ?? this.timestamp,
      options: options ?? this.options,
    );
  }
}
