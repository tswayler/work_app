import 'dart:async';
import 'package:flutter/material.dart';
import 'package:popup_banner/popup_banner.dart'; // Import the popup_banner package
// Import the image repository

class CarouselWidget extends StatefulWidget {
  final List<String> images;

  const CarouselWidget({super.key, required this.images});

  @override
  _CarouselWidgetState createState() => _CarouselWidgetState();
}

class _CarouselWidgetState extends State<CarouselWidget> {
  int _currentIndex = 0;
  late Timer _carouselTimer;
  final _pageController = PageController();

  @override
  void initState() {
    super.initState();
    _startAutoSlide();
  }

  @override
  void dispose() {
    _carouselTimer.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startAutoSlide() {
    _carouselTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_currentIndex < widget.images.length - 1) {
        _currentIndex++;
      } else {
        _currentIndex = 0;
      }
      _pageController.animateToPage(
        _currentIndex,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 300, // Increased height for better visibility
      child: PageView.builder(
        controller: _pageController,
        itemCount: widget.images.length,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () => _showFullScreenPopup(context, index),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                widget.images[index],
                fit: BoxFit.cover, // Ensure the image scales proportionally
                alignment: Alignment.center, // Center the image in its container
              ),
            ),
          );
        },
      ),
    );
  }

  void _showFullScreenPopup(BuildContext context, int index) {
    PopupBanner(
      context: context,
      images: widget.images, // Use images from widget parameter
      fromNetwork: false, // Specify that the images are local
      onClick: (imageIndex) {
        // Handle any actions when the image is clicked
        Navigator.pop(context);
      },
    ).show(); // Display the popup banner
  }
}
