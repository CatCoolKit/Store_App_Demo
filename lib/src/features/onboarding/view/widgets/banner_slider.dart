import 'dart:async';

import 'package:flutter/material.dart';

class BannerSlider extends StatefulWidget {
  const BannerSlider({
    super.key,
    required this.images,
  });

  final List<String> images;

  @override
  State<BannerSlider> createState() => _BannerSliderState();
}

class _BannerSliderState extends State<BannerSlider> {
  static const int _virtualItemCount = 10000;
  late final PageController _pageController;
  Timer? _timer;
  late int _currentPage;

  @override
  void initState() {
    super.initState();
    final startPage = widget.images.isEmpty
        ? 0
        : (_virtualItemCount ~/ 2) - ((_virtualItemCount ~/ 2) % widget.images.length);
    _currentPage = startPage;
    _pageController = PageController(initialPage: startPage);
    _startAutoSlide();
  }

  void _startAutoSlide() {
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted || widget.images.isEmpty) return;
      final nextPage = _currentPage + 1;
      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.images.isEmpty) {
      return const SizedBox.shrink();
    }

    final selectedDotIndex = _currentPage % widget.images.length;

    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: _pageController,
          itemCount: _virtualItemCount,
          onPageChanged: (index) {
            setState(() {
              _currentPage = index;
            });
          },
          itemBuilder: (_, index) => Image.asset(
            widget.images[index % widget.images.length],
            fit: BoxFit.cover,
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 12,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              widget.images.length,
              (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: selectedDotIndex == index ? 14 : 7,
                height: 7,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(99),
                  color: selectedDotIndex == index
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.5),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
