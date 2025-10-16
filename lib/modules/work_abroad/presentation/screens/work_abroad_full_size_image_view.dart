// lib/modules/work_abroad/presentation/screens/work_abroad_full_size_image_view.dart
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
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        title: Text(
          '${_currentIndex + 1} / ${widget.imageUrls.length}',
          style: const TextStyle(color: Colors.white, fontSize: 15),
        ),
        centerTitle: true,
      ),
      body: GestureDetector(
        onVerticalDragUpdate: (details) {
          if (details.primaryDelta != null && details.primaryDelta! > 20) {
            Navigator.of(context).pop();
          }
        },
        child: PageView.builder(
          controller: _pageController,
          onPageChanged: (i) => setState(() => _currentIndex = i),
          itemCount: widget.imageUrls.length,
          itemBuilder: (context, index) {
            final imagePath = widget.imageUrls[index];
            return Center(
              child: Hero(
                tag: 'work-abroad-carousel-$index',
                transitionOnUserGestures: true,
                child: _FadeScaleOnShow(
                  // Animate each page the first time it’s shown
                  key: ValueKey('fade-scale-$index'),
                  duration: const Duration(milliseconds: 250),
                  beginScale: 0.96,
                  child: InteractiveViewer(
                    panEnabled: true,
                    minScale: 0.8,
                    maxScale: 4.0,
                    child: Image.asset(
                      imagePath,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Simple fade + scale in when the widget is built (nice after Hero settles)
class _FadeScaleOnShow extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final double beginScale;

  const _FadeScaleOnShow({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 250),
    this.beginScale = 0.96,
  });

  @override
  State<_FadeScaleOnShow> createState() => _FadeScaleOnShowState();
}

class _FadeScaleOnShowState extends State<_FadeScaleOnShow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _opacity;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
    _opacity = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _scale = Tween<double>(begin: widget.beginScale, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    // kick off after first frame so Hero flight completes first
    WidgetsBinding.instance.addPostFrameCallback((_) => _ctrl.forward());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, child) => Opacity(
        opacity: _opacity.value,
        child: Transform.scale(scale: _scale.value, child: child),
      ),
      child: widget.child,
    );
  }
}
