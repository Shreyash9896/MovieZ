import 'package:flutter/material.dart';

/// A drop-in replacement for flutter_staggered_animations that uses only
/// Flutter's built-in animation stack.
///
/// Wraps [itemCount] items built by [itemBuilder] so each child fades in
/// and slides up with a small staggered delay — no third-party package needed.
class StaggeredList extends StatefulWidget {
  final int itemCount;
  final Widget Function(BuildContext context, int index) itemBuilder;
  final Axis scrollDirection;
  final ScrollController? controller;
  final EdgeInsetsGeometry? padding;
  final Duration itemDuration;
  final Duration staggerDelay;

  const StaggeredList({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.scrollDirection = Axis.vertical,
    this.controller,
    this.padding,
    this.itemDuration = const Duration(milliseconds: 350),
    this.staggerDelay = const Duration(milliseconds: 60),
  });

  @override
  State<StaggeredList> createState() => _StaggeredListState();
}

class _StaggeredListState extends State<StaggeredList>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // Total duration covers all items staggered.
    final total = widget.itemDuration +
        widget.staggerDelay * (widget.itemCount.clamp(0, 20));
    _controller = AnimationController(vsync: this, duration: total)..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Animation<double> _animFor(int index) {
    final delayMs = widget.staggerDelay.inMilliseconds * index;
    final durationMs = widget.itemDuration.inMilliseconds;
    final totalMs = _controller.duration!.inMilliseconds;
    final start = (delayMs / totalMs).clamp(0.0, 1.0);
    final end = ((delayMs + durationMs) / totalMs).clamp(0.0, 1.0);
    return CurvedAnimation(
      parent: _controller,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      scrollDirection: widget.scrollDirection,
      controller: widget.controller,
      padding: widget.padding,
      itemCount: widget.itemCount,
      itemBuilder: (context, index) {
        final anim = _animFor(index);
        return AnimatedBuilder(
          animation: anim,
          builder: (context, child) => FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: widget.scrollDirection == Axis.horizontal
                    ? const Offset(0.25, 0)
                    : const Offset(0, 0.15),
                end: Offset.zero,
              ).animate(anim),
              child: child,
            ),
          ),
          child: widget.itemBuilder(context, index),
        );
      },
    );
  }
}
