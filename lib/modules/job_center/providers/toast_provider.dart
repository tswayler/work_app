import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/toast_message.dart';

final toastProvider = StateProvider<ToastMessage?>((ref) => null);

final toastShownProvider = StateProvider<bool>((ref) => false);
