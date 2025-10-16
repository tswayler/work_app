// lib/modules/work_abroad/presentation/widgets/work_abroad_carousel.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import '../../providers/work_abroad_carousel_image_provider.dart';

class WorkAbroadCarousel extends ConsumerStatefulWidget {
  const WorkAbroadCarousel({super.key});

  @override
  ConsumerState<WorkAbroadCarousel> createState() => _WorkAbroadCarouselState();
}

class _WorkAbroadCarouselState extends ConsumerState<WorkAbroadCarousel> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(workAbroadCarouselProvider.notifier).preloadImages(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(workAbroadCarouselProvider);

    return Padding(
      padding: const EdgeInsets.only(top: 16.0),
      child: CarouselSlider(
        options: CarouselOptions(
          height: 200.0,
          autoPlay: true,
          enlargeCenterPage: true,
          aspectRatio: 2.0,
          viewportFraction: 0.9,
        ),
        items: state.imgList.asMap().entries.map((entry) {
          final index = entry.key;
          final assetPath = entry.value;
          final isLoading = (index < state.isLoading.length)
              ? state.isLoading[index]
              : true;

          return GestureDetector(
            onTap: () {
              context.pushNamed(
                'work-abroad-full-images',
                extra: {
                  'images': state.imgList,
                  'initialIndex': index,
                },
              );
            },
            child: Hero(
              tag: 'work-abroad-carousel-$index',
              transitionOnUserGestures: true,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (isLoading)
                      Shimmer.fromColors(
                        baseColor: Colors.grey.shade300,
                        highlightColor: Colors.grey.shade100,
                        period: const Duration(seconds: 2),
                        child: Container(color: Colors.grey.shade300),
                      )
                    else
                      Image.asset(
                        assetPath,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        key: ValueKey(assetPath),
                      ),

                    // subtle gradient overlay for depth
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              Colors.black.withOpacity(0.25),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),

                    // bottom caption overlay (optional)
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.35),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.image, size: 14, color: Colors.white),
                            const SizedBox(width: 6),
                            Text(
                              'Slide ${index + 1}',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(color: Colors.white),
                            ),
                          ],
                        ),
                      ),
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
}
