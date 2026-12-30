import 'package:flutter/material.dart';

import '../theme/pos_theme.dart';

/// Reusable pulsing skeleton box.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius = 6,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: PosTheme.line,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Reusable line-list skeleton placeholder.
class LineListSkeleton extends StatefulWidget {
  const LineListSkeleton({super.key, this.itemCount = 6});

  final int itemCount;

  @override
  State<LineListSkeleton> createState() => _LineListSkeletonState();
}

class _LineListSkeletonState extends State<LineListSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _opacity = Tween<double>(begin: 0.45, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: ListView.separated(
        itemCount: widget.itemCount,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) => Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: PosTheme.line),
          ),
          child: Row(
            children: const [
              SkeletonBox(width: 42, height: 42, radius: 9),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(width: 140, height: 14),
                    SizedBox(height: 8),
                    SkeletonBox(width: 96, height: 11),
                  ],
                ),
              ),
              SizedBox(width: 12),
              SkeletonBox(width: 56, height: 18, radius: 6),
            ],
          ),
        ),
      ),
    );
  }
}