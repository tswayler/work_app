enum ToastType {
  success,
  error,
  welcome,
}

class ToastMessage {
  final ToastType type;
  final String message;
  final String? name; // Optional for welcome

  ToastMessage({
    required this.type,
    required this.message,
    this.name,
  });
}
