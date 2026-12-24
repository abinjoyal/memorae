import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:memorae/core/constants/app_constants.dart';
import 'package:memorae/core/theme/app_colors.dart';
import 'package:memorae/core/theme/app_dimensions.dart';
import 'package:memorae/core/theme/app_text_styles.dart';

/// Action item displayed in [RadialAddMenu].
class RadialMenuItem {
  const RadialMenuItem({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
}

/// Bottom-right expandable quarter-circle radial menu for adding content.
class RadialAddMenu extends StatefulWidget {
  const RadialAddMenu({
    required this.items,
    super.key,
  });

  final List<RadialMenuItem> items;

  @override
  State<RadialAddMenu> createState() => _RadialAddMenuState();
}

class _RadialAddMenuState extends State<RadialAddMenu>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _expandAnimation;
  bool _isOpen = false;

  static const double _baseMargin = AppDimensions.screenPadding;
  static const double _radius = 92.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppConstants.defaultAnimationDuration,
    );
    _expandAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeIn,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _isOpen = !_isOpen;
      if (_isOpen) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  void _closeAndRun(VoidCallback action) {
    if (_isOpen) {
      setState(() {
        _isOpen = false;
        _controller.reverse();
      });
    }
    action();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (_isOpen)
          GestureDetector(
            onTap: _toggle,
            behavior: HitTestBehavior.opaque,
            child: Container(
              color: Colors.black.withValues(alpha: 0.18),
            ),
          ),
        ..._buildRadialItems(),
        Positioned(
          right: _baseMargin,
          bottom: _baseMargin,
          child: FloatingActionButton(
            backgroundColor: AppColors.primaryGreen,
            foregroundColor: AppColors.white,
            elevation: 3,
            onPressed: _toggle,
            child: AnimatedRotation(
              turns: _isOpen ? 0.125 : 0.0,
              duration: AppConstants.defaultAnimationDuration,
              child: const Icon(Icons.add, size: 28),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildRadialItems() {
    final count = widget.items.length;
    if (count == 0) return const [];

    return List.generate(count, (index) {
      final angleStep = count == 1 ? 0.0 : (math.pi / 2) / (count - 1);
      final angle = index * angleStep;

      return AnimatedBuilder(
        animation: _expandAnimation,
        builder: (context, child) {
          final progress = _expandAnimation.value.clamp(0.0, 1.2);
          final distance = _radius * progress;
          final dx = distance * math.sin(angle);
          final dy = distance * math.cos(angle);

          return Positioned(
            right: _baseMargin + dx,
            bottom: _baseMargin + dy,
            child: IgnorePointer(
              ignoring: !_isOpen,
              child: Opacity(
                opacity: _expandAnimation.value.clamp(0.0, 1.0),
                child: Transform.scale(
                  scale: _expandAnimation.value.clamp(0.0, 1.0),
                  child: child,
                ),
              ),
            ),
          );
        },
        child: _RadialActionButton(
          item: widget.items[index],
          onPressed: () => _closeAndRun(widget.items[index].onTap),
        ),
      );
    });
  }
}

class _RadialActionButton extends StatelessWidget {
  const _RadialActionButton({
    required this.item,
    required this.onPressed,
  });

  final RadialMenuItem item;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final letter = item.label.isNotEmpty ? item.label[0].toUpperCase() : '';

    return Tooltip(
      message: item.label,
      child: Material(
        color: AppColors.white,
        shape: const CircleBorder(
          side: BorderSide(color: AppColors.divider),
        ),
        elevation: 3,
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 42,
            height: 42,
            child: Center(
              child: Text(
                letter,
                style: AppTextStyles.headingSmall.copyWith(
                  color: AppColors.primaryGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
