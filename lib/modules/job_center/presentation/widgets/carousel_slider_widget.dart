import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:shimmer/shimmer.dart'; // updated import for shimmer 3.0.0
import 'package:work_app/modules/job_center/presentation/widgets/full_size_image_view.dart';
import '../../providers/carousel_image_provider.dart';


class ImageCarousel extends ConsumerStatefulWidget {
  const ImageCarousel({super.key});

  @override
  _ImageCarouselState createState() => _ImageCarouselState();
}

class _ImageCarouselState extends ConsumerState<ImageCarousel> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(carouselImageProvider.notifier).preloadImages(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final carouselState = ref.watch(carouselImageProvider);

    return Padding(
      padding: const EdgeInsets.only(top: 36.0),
      child: CarouselSlider(
        options: CarouselOptions(
          height: 200.0,
          autoPlay: true,
          enlargeCenterPage: true,
          aspectRatio: 2.0,
        ),
        items: carouselState.imgList.asMap().entries.map((entry) {
          int index = entry.key;
          String item = entry.value;
          return GestureDetector(
            onTap: () => _openFullSizeImage(context, index),
            child: Container(
              child: Center(
                child: Stack(
                  children: [
                    if (carouselState.isLoading[index])
                      Shimmer.fromColors(
                        baseColor: Colors.grey.shade300,
                        highlightColor: Colors.grey.shade100,
                        period: const Duration(seconds: 2),
                        child: Container(
                          width: double.infinity,
                          height: 200,
                          color: Colors.grey.shade300,
                        ),
                      )
                    else
                      Image.asset(
                        item,
                        fit: BoxFit.cover,
                        width: 1000,
                        key: UniqueKey(),
                      ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  void _openFullSizeImage(BuildContext context, int initialIndex) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FullSizeImageView(
          imageUrls: ref.read(carouselImageProvider).imgList,
          initialIndex: initialIndex,
        ),
      ),
    );
  }
}
