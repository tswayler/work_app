import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/local_storage.dart';
import '../models/user_model.dart';

final userProvider = FutureProvider<User>((ref) async {
  final user = await LocalStorage.getSavedUser();
  if (user == null) {
    throw Exception('User not found');
  }
  return user;
});
