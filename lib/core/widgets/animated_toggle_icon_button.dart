import 'package:flutter/material.dart';

class AnimatedToggleIconButton extends StatefulWidget {
  final bool isActive;
  final IconData activeIcon;
  final IconData inactiveIcon;
  final Color? activeColor;
  final VoidCallback onPressed;
  final String activeTooltip;
  final String inactiveTooltip;

  const AnimatedToggleIconButton({
    super.key,
    required this.isActive,
    required this.activeIcon,
    required this.inactiveIcon,
    required this.onPressed,
    this.activeColor,
    this.activeTooltip = 'Remove',
    this.inactiveTooltip = 'Add',
  });

  @override
  State<AnimatedToggleIconButton> createState() =>
      _AnimatedToggleIconButtonState();
}

class _AnimatedToggleIconButtonState extends State<AnimatedToggleIconButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.35)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.35, end: 1.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 50,
      ),
    ]).animate(_controller);
  }

  @override
  void didUpdateWidget(AnimatedToggleIconButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isActive != widget.isActive && widget.isActive) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = widget.isActive
        ? (widget.activeColor ?? theme.colorScheme.primary)
        : theme.colorScheme.onSurfaceVariant;

    return ScaleTransition(
      scale: _scale,
      child: IconButton.filledTonal(
        tooltip: widget.isActive ? widget.activeTooltip : widget.inactiveTooltip,
        onPressed: widget.onPressed,
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: Icon(
            widget.isActive ? widget.activeIcon : widget.inactiveIcon,
            key: ValueKey(widget.isActive),
            color: color,
          ),
        ),
      ),
    );
  }
}
