// lib/providers/carousel_image_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/carousel_image_state.dart';
import 'package:flutter/material.dart';

class CarouselImageNotifier extends StateNotifier<CarouselImageState> {
  CarouselImageNotifier()
      : super(CarouselImageState(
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
  ));

  void preloadImages(BuildContext context) {
    for (int i = 0; i < state.imgList.length; i++) {
      final Image image = Image.asset(state.imgList[i]);
      image.image.resolve(const ImageConfiguration()).addListener(
        ImageStreamListener((info, call) {
          _handleImageLoad(i);
        }),
      );
    }
  }

  void _handleImageLoad(int index) {
    final updatedLoadingState = List<bool>.from(state.isLoading)
      ..[index] = false;
    state = state.copyWith(isLoading: updatedLoadingState);
  }
}

// Riverpod provider
final carouselImageProvider =
StateNotifierProvider<CarouselImageNotifier, CarouselImageState>(
      (ref) => CarouselImageNotifier(),
);
