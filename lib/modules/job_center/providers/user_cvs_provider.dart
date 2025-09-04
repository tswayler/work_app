import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../config/config.dart';
import '../models/cv.dart';
import 'user_provider.dart';

final userCvsProvider = FutureProvider<List<CV>>((ref) async {
  final userAsync = await ref.watch(userProvider.future);

  final userId = userAsync.id;
  final uri = Uri.parse(AppConfig.getUserCvsUrl).replace(queryParameters: {
    'user_id': userId.toString(),
  });

  final response = await http.get(uri);

  if (response.statusCode == 200) {
    final List<dynamic> data = jsonDecode(response.body);
    return data.map((e) => CV.fromMap(e)).toList();
  } else {
    throw Exception('Failed to load CVs: ${response.body}');
  }
});
