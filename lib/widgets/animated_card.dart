import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Animated card with entrance animations
class AnimatedCard extends StatefulWidget {
  final Widget child;
  final int index;
  final Duration delay;
  final Duration duration;
  final AnimatedCardStyle style;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;
  final List<BoxShadow>? boxShadow;
  final Border? border;
  
  const AnimatedCard({
    Key? key,
    required this.child,
    this.index = 0,
    this.delay = const Duration(milliseconds: 50),
    this.duration = const Duration(milliseconds: 400),
    this.style = AnimatedCardStyle.slideUp,
    this.onTap,
    this.padding,
    this.margin,
    this.borderRadius,
    this.backgroundColor,
    this.boxShadow,
    this.border,
  }) : super(key: key);

  @override
  State<AnimatedCard> createState() => _AnimatedCardState();
}

class _AnimatedCardState extends State<AnimatedCard> with SingleTickerProviderStateMixin {
  late AnimationController _pressController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    Widget card = GestureDetector(
      onTapDown: widget.onTap != null ? (_) => _pressController.forward() : null,
      onTapUp: widget.onTap != null ? (_) {
        _pressController.reverse();
        widget.onTap?.call();
      } : null,
      onTapCancel: widget.onTap != null ? () => _pressController.reverse() : null,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              padding: widget.padding ?? const EdgeInsets.all(16),
              margin: widget.margin,
              decoration: BoxDecoration(
                color: widget.backgroundColor ?? (isDark ? const Color(0xFF1E1E30) : Colors.white),
                borderRadius: widget.borderRadius ?? BorderRadius.circular(16),
                border: widget.border ?? Border.all(
                  color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
                ),
                boxShadow: widget.boxShadow ?? [
                  BoxShadow(
                    color: isDark ? Colors.black.withOpacity(0.2) : Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: child,
            ),
          );
        },
        child: widget.child,
      ),
    );
    
    // Apply entrance animation based on style
    final staggeredDelay = Duration(milliseconds: widget.delay.inMilliseconds * widget.index);
    
    switch (widget.style) {
      case AnimatedCardStyle.slideUp:
        return card
            .animate(delay: staggeredDelay)
            .fadeIn(duration: widget.duration, curve: Curves.easeOut)
            .slideY(begin: 0.15, duration: widget.duration, curve: Curves.easeOutCubic);
            
      case AnimatedCardStyle.slideLeft:
        return card
            .animate(delay: staggeredDelay)
            .fadeIn(duration: widget.duration, curve: Curves.easeOut)
            .slideX(begin: 0.1, duration: widget.duration, curve: Curves.easeOutCubic);
            
      case AnimatedCardStyle.slideRight:
        return card
            .animate(delay: staggeredDelay)
            .fadeIn(duration: widget.duration, curve: Curves.easeOut)
            .slideX(begin: -0.1, duration: widget.duration, curve: Curves.easeOutCubic);
            
      case AnimatedCardStyle.scale:
        return card
            .animate(delay: staggeredDelay)
            .fadeIn(duration: widget.duration, curve: Curves.easeOut)
            .scale(begin: const Offset(0.9, 0.9), duration: widget.duration, curve: Curves.easeOutCubic);
            
      case AnimatedCardStyle.fade:
        return card
            .animate(delay: staggeredDelay)
            .fadeIn(duration: widget.duration, curve: Curves.easeOut);
            
      case AnimatedCardStyle.flipY:
        return card
            .animate(delay: staggeredDelay)
            .fadeIn(duration: widget.duration, curve: Curves.easeOut)
            .flipV(begin: 0.1, duration: widget.duration, curve: Curves.easeOutCubic);
            
      case AnimatedCardStyle.none:
        return card;
    }
  }
}

enum AnimatedCardStyle {
  slideUp,
  slideLeft,
  slideRight,
  scale,
  fade,
  flipY,
  none,
}

/// Staggered list of animated cards
class AnimatedCardList extends StatelessWidget {
  final List<Widget> children;
  final AnimatedCardStyle style;
  final Duration staggerDelay;
  final Duration itemDuration;
  final EdgeInsetsGeometry? padding;
  final double spacing;
  
  const AnimatedCardList({
    Key? key,
    required this.children,
    this.style = AnimatedCardStyle.slideUp,
    this.staggerDelay = const Duration(milliseconds: 50),
    this.itemDuration = const Duration(milliseconds: 400),
    this.padding,
    this.spacing = 12,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? EdgeInsets.zero,
      child: Column(
        children: children.asMap().entries.map((entry) {
          final index = entry.key;
          final child = entry.value;
          
          return Padding(
            padding: EdgeInsets.only(bottom: index < children.length - 1 ? spacing : 0),
            child: AnimatedCard(
              index: index,
              delay: staggerDelay,
              duration: itemDuration,
              style: style,
              padding: EdgeInsets.zero,
              backgroundColor: Colors.transparent,
              boxShadow: const [],
              border: Border.all(color: Colors.transparent),
              child: child,
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Pull to refresh wrapper with animation
class AnimatedRefreshIndicator extends StatelessWidget {
  final Widget child;
  final Future<void> Function() onRefresh;
  final Color? color;
  final Color? backgroundColor;
  
  const AnimatedRefreshIndicator({
    Key? key,
    required this.child,
    required this.onRefresh,
    this.color,
    this.backgroundColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: color ?? const Color(0xFF667EEA),
      backgroundColor: backgroundColor ?? (theme.brightness == Brightness.dark 
          ? const Color(0xFF1E1E30) 
          : Colors.white),
      strokeWidth: 2.5,
      displacement: 60,
      edgeOffset: 20,
      child: child,
    );
  }
}

/// Animated button with press effect
class AnimatedButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final Color? color;
  final Gradient? gradient;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final List<BoxShadow>? boxShadow;
  final double width;
  final double height;
  
  const AnimatedButton({
    Key? key,
    required this.child,
    this.onPressed,
    this.color,
    this.gradient,
    this.padding,
    this.borderRadius,
    this.boxShadow,
    this.width = double.infinity,
    this.height = 52,
  }) : super(key: key);

  @override
  State<AnimatedButton> createState() => _AnimatedButtonState();
}

class _AnimatedButtonState extends State<AnimatedButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _opacityAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (widget.onPressed != null) {
      _controller.forward();
    }
  }

  void _handleTapUp(TapUpDetails details) {
    if (widget.onPressed != null) {
      _controller.reverse().then((_) {
        widget.onPressed?.call();
      });
    }
  }

  void _handleTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Opacity(
              opacity: _opacityAnimation.value,
              child: Container(
                width: widget.width,
                height: widget.height,
                padding: widget.padding ?? const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                decoration: BoxDecoration(
                  color: widget.gradient == null ? widget.color ?? const Color(0xFF667EEA) : null,
                  gradient: widget.gradient ?? LinearGradient(
                    colors: [
                      widget.color ?? const Color(0xFF667EEA),
                      (widget.color ?? const Color(0xFF667EEA)).withOpacity(0.8),
                    ],
                  ),
                  borderRadius: widget.borderRadius ?? BorderRadius.circular(14),
                  boxShadow: widget.boxShadow ?? [
                    BoxShadow(
                      color: (widget.color ?? const Color(0xFF667EEA)).withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Center(child: child),
              ),
            ),
          );
        },
        child: widget.child,
      ),
    );
  }
}

/// Shimmer loading placeholder
class ShimmerLoading extends StatefulWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;
  final bool isDark;
  
  const ShimmerLoading({
    Key? key,
    this.width = double.infinity,
    this.height = 16,
    this.borderRadius,
    this.isDark = false,
  }) : super(key: key);

  @override
  State<ShimmerLoading> createState() => _ShimmerLoadingState();
}

class _ShimmerLoadingState extends State<ShimmerLoading> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
    
    _animation = Tween<double>(begin: -2, end: 2).animate(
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
    final baseColor = widget.isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB);
    final highlightColor = widget.isDark ? const Color(0xFF3D3D54) : const Color(0xFFF3F4F6);
    
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius ?? BorderRadius.circular(8),
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              stops: [
                0.0,
                (_animation.value + 2) / 4,
                1.0,
              ],
              colors: [
                baseColor,
                highlightColor,
                baseColor,
              ],
            ),
          ),
        );
      },
    );
  }
}
