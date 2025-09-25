import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/bmu_notifications.dart';

class BMUNotificationNotifier extends StateNotifier<List<BMUNotification>> {
  BMUNotificationNotifier() : super([]);

  void addNotification(BMUNotification notification) {
    state = [...state, notification];
  }

  void removeNotification(String id) {
    state = state.where((n) => n.id != id).toList();
  }

  void markAsRead(String id) {
    state = state.map((n) {
      if (n.id == id) return n.copyWith(isRead: true);
      return n;
    }).toList();
  }
}

final bmuNotificationProvider =
StateNotifierProvider<BMUNotificationNotifier, List<BMUNotification>>(
      (ref) => BMUNotificationNotifier(),
);
