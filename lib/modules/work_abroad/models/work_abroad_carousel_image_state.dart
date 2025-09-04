// lib/models/carousel_image_state.dart
class CarouselImageState {
  final List<String> imgList;
  final List<bool> isLoading;

  const CarouselImageState({
    required this.imgList,
    required this.isLoading,
  });

  CarouselImageState copyWith({
    List<String>? imgList,
    List<bool>? isLoading,
  }) {
    return CarouselImageState(
      imgList: imgList ?? this.imgList,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
