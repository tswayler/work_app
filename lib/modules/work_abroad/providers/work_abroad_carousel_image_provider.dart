// lib/modules/work_abroad/providers/work_abroad_carousel_image_provider.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/work_abroad_carousel_image_state.dart' show CarouselImageState;

class WorkAbroadCarouselImageNotifier extends StateNotifier<CarouselImageState> {
  WorkAbroadCarouselImageNotifier()
      : super(
    CarouselImageState(
      imgList: [
        'assets/images/pic1.jpg',
        'assets/images/pic2.jpg',
        'assets/images/pic3.jpg',
        'assets/images/pic4.jpg',
        'assets/images/pic5.jpg',
        'assets/images/pic6.jpg',
        'assets/images/pic7.jpg',
        'assets/images/pic8.jpg',
        'assets/images/pic9.jpg',
      ],
      isLoading: List<bool>.filled(9, true),
    ),
  );

  void preloadImages(BuildContext context) {
    for (int i = 0; i < state.imgList.length; i++) {
      final image = Image.asset(state.imgList[i]);
      image.image.resolve(const ImageConfiguration()).addListener(
        ImageStreamListener((_, __) {
          final updated = List<bool>.from(state.isLoading)..[i] = false;
          state = state.copyWith(isLoading: updated);
        }),
      );
    }
  }
}

final workAbroadCarouselProvider =
StateNotifierProvider<WorkAbroadCarouselImageNotifier, CarouselImageState>(
      (ref) => WorkAbroadCarouselImageNotifier(),
);
