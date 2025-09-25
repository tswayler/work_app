import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/work_abroad_notifications.dart';

class WorkAbroadNotificationNotifier
    extends StateNotifier<List<WorkAbroadNotification>> {
  static const _storageKey = 'wa_notifications';

  WorkAbroadNotificationNotifier() : super([]) {
    _loadNotifications();
  }

  /// 🔹 Load notifications from SharedPreferences
  Future<void> _loadNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_storageKey);

    if (jsonString != null) {
      final decoded = json.decode(jsonString) as List;
      state = decoded
          .map((item) => WorkAbroadNotification.fromJson(item))
          .toList();
    }
  }

  /// 🔹 Save notifications to SharedPreferences
  Future<void> _saveNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = json.encode(state.map((n) => n.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  /// 🔹 Add new notification
  void addNotification(WorkAbroadNotification notification) {
    state = [...state, notification];
    _saveNotifications();
  }

  /// 🔹 Mark one as read
  void markAsRead(String notificationId) {
    state = state.map((n) {
      if (n.id == notificationId) {
        return n.copyWith(isRead: true);
      }
      return n;
    }).toList();
    _saveNotifications();
  }

  /// 🔹 Mark all as read
  void markAllAsRead() {
    state = [for (final n in state) n.copyWith(isRead: true)];
    _saveNotifications();
  }

  /// 🔹 Remove one notification
  void removeNotification(String id) {
    state = state.where((n) => n.id != id).toList();
    _saveNotifications();
  }

  /// 🔹 Clear all notifications
  void clearAll() {
    state = [];
    _saveNotifications();
  }
}

final workAbroadNotificationsProvider = StateNotifierProvider<
    WorkAbroadNotificationNotifier, List<WorkAbroadNotification>>(
      (ref) => WorkAbroadNotificationNotifier(),
);
