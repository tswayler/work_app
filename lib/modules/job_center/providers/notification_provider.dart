import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/notification.dart';

class NotificationNotifier extends StateNotifier<List<AppNotification>> {
  static const _storageKey = 'notifications';

  NotificationNotifier() : super([]) {
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_storageKey);

    if (jsonString != null) {
      final decoded = json.decode(jsonString) as List;
      state = decoded.map((item) => AppNotification.fromJson(item)).toList();
    }
  }

  Future<void> _saveNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = json.encode(state.map((n) => n.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  void addNotification(AppNotification notification) {
    state = [...state, notification];
    _saveNotifications();
  }

  void updateNotification(String notificationId) {
    state = state.map((notification) {
      if (notification.id == notificationId) {
        return notification.copyWith(isRead: true);
      }
      return notification;
    }).toList();
    _saveNotifications();
  }
}

final notificationProvider = StateNotifierProvider<NotificationNotifier, List<AppNotification>>(
      (ref) => NotificationNotifier(),
);

