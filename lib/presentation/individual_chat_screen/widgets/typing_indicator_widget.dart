import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

/// Widget for showing typing indicator when contact is typing
class TypingIndicatorWidget extends StatefulWidget {
  final String contactName;

  const TypingIndicatorWidget({
    Key? key,
    required this.contactName,
  }) : super(key: key);

  @override
  State<TypingIndicatorWidget> createState() => _TypingIndicatorWidgetState();
}

class _TypingIndicatorWidgetState extends State<TypingIndicatorWidget>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
        duration: const Duration(milliseconds: 1200), vsync: this);
    _animation = Tween(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _animationController, curve: Curves.easeInOut));
    _animationController.repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        child: Row(children: [
          Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text('${widget.contactName} is typing',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontStyle: FontStyle.italic)),
                SizedBox(width: 8.w),
                AnimatedBuilder(
                    animation: _animation,
                    builder: (context, child) {
                      return Row(
                          children: List.generate(3, (index) {
                        final delay = index * 0.2;
                        final animationValue =
                            (_animation.value - delay).clamp(0.0, 1.0);
                        final opacity =
                            (math.sin(animationValue * math.pi)).abs();

                        return Container(
                            margin: EdgeInsets.only(right: index < 2 ? 2.w : 0),
                            child: Opacity(
                                opacity: opacity,
                                child: Container(
                                    width: 4.w,
                                    height: 4.w,
                                    decoration: BoxDecoration(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurfaceVariant,
                                        shape: BoxShape.circle))));
                      }));
                    }),
              ])),
          SizedBox(width: 48.w), // Balance for message alignment
        ]));
  }
}

// Import for math functions
