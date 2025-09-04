import 'package:flutter_riverpod/flutter_riverpod.dart';

final locationSearchProvider = StateProvider<String>((ref) => '');


final locationProvider = StateNotifierProvider<LocationNotifier, String?>(
      (ref) => LocationNotifier(),
);

class LocationNotifier extends StateNotifier<String?> {
  LocationNotifier() : super(null);

  void selectLocation(String location) {
    state = location;
  }
}
