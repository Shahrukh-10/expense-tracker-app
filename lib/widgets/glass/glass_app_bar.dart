import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show AsyncCallback;
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';

/// Premium Glass App Bar with blur effect
class GlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final Widget? titleWidget;
  final Widget? leading;
  final List<Widget>? actions;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final double height;
  final double blurAmount;
  final bool centerTitle;
  final Color? backgroundColor;
  final Widget? flexibleSpace;
  final bool pinned;
  final bool floating;
  final double elevation;
  final PreferredSizeWidget? bottom;

  const GlassAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.leading,
    this.actions,
    this.showBackButton = true,
    this.onBackPressed,
    this.height = kToolbarHeight,
    this.blurAmount = 15,
    this.centerTitle = true,
    this.backgroundColor,
    this.flexibleSpace,
    this.pinned = true,
    this.floating = false,
    this.elevation = 0,
    this.bottom,
  });

  @override
  Size get preferredSize => Size.fromHeight(
        height + (bottom?.preferredSize.height ?? 0),
      );

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canPop = Navigator.of(context).canPop();
    
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurAmount, sigmaY: blurAmount),
        child: Container(
          decoration: BoxDecoration(
            color: backgroundColor ??
                (isDark
                    ? AppColors.darkSurface.withOpacity(0.8)
                    : AppColors.lightSurface.withOpacity(0.8)),
            border: Border(
              bottom: BorderSide(
                color: isDark
                    ? Colors.white.withOpacity(0.1)
                    : Colors.grey.shade200,
                width: 0.5,
              ),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: height,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      children: [
                        // Leading
                        if (leading != null)
                          leading!
                        else if (showBackButton && canPop)
                          GlassBackButton(onPressed: onBackPressed),
                        
                        // Title
                        Expanded(
                          child: centerTitle
                              ? Center(child: _buildTitle(isDark))
                              : Padding(
                                  padding: const EdgeInsets.only(left: 8),
                                  child: _buildTitle(isDark),
                                ),
                        ),
                        
                        // Actions
                        if (actions != null) ...actions!,
                        
                        // Spacer if back button is shown but no actions
                        if (showBackButton && canPop && actions == null)
                          const SizedBox(width: 48),
                      ],
                    ),
                  ),
                ),
                if (bottom != null) bottom!,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTitle(bool isDark) {
    if (titleWidget != null) return titleWidget!;
    if (title == null) return const SizedBox.shrink();
    
    return Text(
      title!,
      style: TextStyle(
        color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
      ),
    );
  }
}

/// Glass back button
class GlassBackButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final IconData icon;
  final double size;

  const GlassBackButton({
    super.key,
    this.onPressed,
    this.icon = Icons.arrow_back_ios_rounded,
    this.size = 40,
  });

  @override
  State<GlassBackButton> createState() => _GlassBackButtonState();
}

class _GlassBackButtonState extends State<GlassBackButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: GestureDetector(
            onTapDown: (_) {
              _controller.forward();
              HapticFeedback.lightImpact();
            },
            onTapUp: (_) => _controller.reverse(),
            onTapCancel: () => _controller.reverse(),
            onTap: () {
              if (widget.onPressed != null) {
                widget.onPressed!();
              } else {
                Navigator.of(context).maybePop();
              }
            },
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withOpacity(0.1)
                    : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(widget.size / 3),
              ),
              child: Center(
                child: Icon(
                  widget.icon,
                  color: isDark
                      ? Colors.white
                      : AppColors.lightTextPrimary,
                  size: widget.size * 0.45,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Glass app bar action button
class GlassAppBarAction extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final Color? iconColor;
  final bool showBadge;
  final String? badgeText;
  final Color? badgeColor;

  const GlassAppBarAction({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.iconColor,
    this.showBadge = false,
    this.badgeText,
    this.badgeColor,
  });

  @override
  State<GlassAppBarAction> createState() => _GlassAppBarActionState();
}

class _GlassAppBarActionState extends State<GlassAppBarAction>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    Widget button = AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: GestureDetector(
            onTapDown: (_) {
              _controller.forward();
              HapticFeedback.lightImpact();
            },
            onTapUp: (_) => _controller.reverse(),
            onTapCancel: () => _controller.reverse(),
            onTap: widget.onPressed,
            child: Container(
              width: 40,
              height: 40,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withOpacity(0.1)
                    : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Icon(
                      widget.icon,
                      color: widget.iconColor ??
                          (isDark ? Colors.white : AppColors.lightTextPrimary),
                      size: 20,
                    ),
                  ),
                  // Badge
                  if (widget.showBadge)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: widget.badgeText != null
                            ? const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 2,
                              )
                            : const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: widget.badgeColor ?? AppColors.danger,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isDark
                                ? AppColors.darkSurface
                                : AppColors.lightSurface,
                            width: 1.5,
                          ),
                        ),
                        child: widget.badgeText != null
                            ? Text(
                                widget.badgeText!,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            : null,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
    
    if (widget.tooltip != null) {
      button = Tooltip(
        message: widget.tooltip!,
        child: button,
      );
    }
    
    return button;
  }
}

/// Glass sliver app bar for scrollable views
class GlassSliverAppBar extends StatelessWidget {
  final String? title;
  final Widget? titleWidget;
  final Widget? leading;
  final List<Widget>? actions;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final double expandedHeight;
  final Widget? flexibleSpace;
  final bool pinned;
  final bool floating;
  final bool snap;
  final double blurAmount;
  final Color? backgroundColor;
  final Widget? bottom;
  final double? collapsedHeight;
  final bool stretch;
  final double stretchTriggerOffset;
  final AsyncCallback? onStretchTrigger;

  const GlassSliverAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.leading,
    this.actions,
    this.showBackButton = true,
    this.onBackPressed,
    this.expandedHeight = 200,
    this.flexibleSpace,
    this.pinned = true,
    this.floating = false,
    this.snap = false,
    this.blurAmount = 15,
    this.backgroundColor,
    this.bottom,
    this.collapsedHeight,
    this.stretch = true,
    this.stretchTriggerOffset = 100,
    this.onStretchTrigger,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canPop = Navigator.of(context).canPop();
    
    return SliverAppBar(
      expandedHeight: expandedHeight,
      collapsedHeight: collapsedHeight,
      pinned: pinned,
      floating: floating,
      snap: snap,
      stretch: stretch,
      stretchTriggerOffset: stretchTriggerOffset,
      onStretchTrigger: onStretchTrigger,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      leading: leading ??
          (showBackButton && canPop
              ? Padding(
                  padding: const EdgeInsets.all(8),
                  child: GlassBackButton(onPressed: onBackPressed),
                )
              : null),
      actions: actions,
      title: titleWidget ??
          (title != null
              ? Text(
                  title!,
                  style: TextStyle(
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                )
              : null),
      centerTitle: true,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Custom flexible space
            if (flexibleSpace != null) flexibleSpace!,
            // Glass overlay
            Positioned.fill(
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(
                    sigmaX: blurAmount * 0.3,
                    sigmaY: blurAmount * 0.3,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          (backgroundColor ??
                                  (isDark
                                      ? AppColors.darkBackground
                                      : AppColors.lightBackground))
                              .withOpacity(0.5),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        collapseMode: CollapseMode.pin,
      ),
      bottom: bottom != null
          ? PreferredSize(
              preferredSize: const Size.fromHeight(48),
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: blurAmount, sigmaY: blurAmount),
                  child: Container(
                    decoration: BoxDecoration(
                      color: (backgroundColor ??
                              (isDark
                                  ? AppColors.darkSurface
                                  : AppColors.lightSurface))
                          .withOpacity(0.8),
                    ),
                    child: bottom,
                  ),
                ),
              ),
            )
          : null,
    );
  }
}
