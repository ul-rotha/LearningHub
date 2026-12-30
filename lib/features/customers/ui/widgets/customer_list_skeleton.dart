import 'package:flutter/material.dart';

import '../../../../core/theme/pos_theme.dart';

/// Smooth pulsing skeleton placeholder displayed while `CustomerFakeApi` loads.
class CustomerListSkeleton extends StatefulWidget {
  const CustomerListSkeleton({
    super.key,
    required this.isWide,
    this.itemCount = 6,
  });

  final bool isWide;
  final int itemCount;

  @override
  State<CustomerListSkeleton> createState() => _CustomerListSkeletonState();
}

class _CustomerListSkeletonState extends State<CustomerListSkeleton>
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
      child: widget.isWide
          ? _TableSkeleton(itemCount: widget.itemCount)
          : _CardListSkeleton(itemCount: widget.itemCount),
    );
  }
}

class _TableSkeleton extends StatelessWidget {
  const _TableSkeleton({required this.itemCount});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: PosTheme.line),
      ),
      child: ListView.separated(
        padding: const EdgeInsets.all(18),
        itemCount: itemCount,
        separatorBuilder: (_, _) => const Divider(
          height: 24,
          color: PosTheme.line,
        ),
        itemBuilder: (context, index) => const Row(
          children: [
            _SkeletonBox(width: 34, height: 34, radius: 999),
            SizedBox(width: 12),
            Expanded(flex: 3, child: _SkeletonBox(height: 14)),
            SizedBox(width: 24),
            Expanded(flex: 3, child: _SkeletonBox(height: 14)),
            SizedBox(width: 24),
            Expanded(flex: 3, child: _SkeletonBox(height: 14)),
            SizedBox(width: 24),
            _SkeletonBox(width: 58, height: 22, radius: 999),
            SizedBox(width: 24),
            _SkeletonBox(width: 50, height: 14),
            SizedBox(width: 24),
            _SkeletonBox(width: 60, height: 14),
          ],
        ),
      ),
    );
  }
}

class _CardListSkeleton extends StatelessWidget {
  const _CardListSkeleton({required this.itemCount});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: itemCount,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: PosTheme.line),
        ),
        child: const Row(
          children: [
            _SkeletonBox(width: 42, height: 42, radius: 999),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SkeletonBox(width: 140, height: 14),
                  SizedBox(height: 8),
                  _SkeletonBox(width: 96, height: 11),
                ],
              ),
            ),
            SizedBox(width: 12),
            _SkeletonBox(width: 56, height: 18, radius: 999),
          ],
        ),
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({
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
