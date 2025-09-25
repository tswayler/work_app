import 'package:flutter/material.dart';

class WorkAbroadFullSizeImageView extends StatefulWidget {
  final List<String> imageUrls;
  final int initialIndex;

  const WorkAbroadFullSizeImageView({
    super.key,
    required this.imageUrls,
    required this.initialIndex,
  });

  @override
  State<WorkAbroadFullSizeImageView> createState() =>
      _WorkAbroadFullSizeImageViewState();
}

class _WorkAbroadFullSizeImageViewState
    extends State<WorkAbroadFullSizeImageView> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: widget.imageUrls.length,
        itemBuilder: (context, index) {
          return InteractiveViewer( // ✅ pinch-to-zoom support
            child: Center(
              child: Image.asset(
                widget.imageUrls[index],
                fit: BoxFit.contain,
              ),
            ),
          );
        },
      ),
    );
  }
}
