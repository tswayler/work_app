class JCChatMessage {
  final String text;
  final bool isUser;
  final bool seen;

  JCChatMessage({
    required this.text,
    required this.isUser,
    this.seen = false,
  });

  Map<String, dynamic> toJson() => {
    'text': text,
    'isUser': isUser,
    'seen': seen,
  };

  factory JCChatMessage.fromJson(Map<String, dynamic> json) => JCChatMessage(
    text: json['text'] as String,
    isUser: json['isUser'] as bool,
    seen: json['seen'] as bool? ?? false,
  );
}
