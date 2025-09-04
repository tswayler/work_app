import 'package:flutter/material.dart';

class FullSizeImageView extends StatefulWidget {
  final List<String> imageUrls;
  final int initialIndex;

  const FullSizeImageView({super.key, required this.imageUrls, required this.initialIndex});

  @override
  _FullSizeImageViewState createState() => _FullSizeImageViewState();
}

class _FullSizeImageViewState extends State<FullSizeImageView> {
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
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: widget.imageUrls.length,
        itemBuilder: (context, index) {
          return Center(
            child: Image.asset(
              widget.imageUrls[index],
              fit: BoxFit.contain,
            ),
          );
        },
      ),
    );
  }
}
