import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';

/// Premium Glass Filter Chip
class GlassChip extends StatefulWidget {
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color? selectedColor;
  final Color? selectedTextColor;
  final bool showCheckmark;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;

  const GlassChip({
    super.key,
    required this.label,
    this.isSelected = false,
    this.onTap,
    this.icon,
    this.selectedColor,
    this.selectedTextColor,
    this.showCheckmark = false,
    this.borderRadius = AppTheme.radiusFull,
    this.padding,
  });

  @override
  State<GlassChip> createState() => _GlassChipState();
}

class _GlassChipState extends State<GlassChip>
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
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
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
    final effectiveSelectedColor = widget.selectedColor ?? AppColors.primary;
    
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: GestureDetector(
            onTapDown: (_) {
              _controller.forward();
              HapticFeedback.selectionClick();
            },
            onTapUp: (_) => _controller.reverse(),
            onTapCancel: () => _controller.reverse(),
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: AppTheme.durationFast,
              padding: widget.padding ??
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                // Background
                color: widget.isSelected
                    ? effectiveSelectedColor.withOpacity(isDark ? 0.25 : 0.15)
                    : isDark
                        ? Colors.white.withOpacity(0.08)
                        : Colors.white.withOpacity(0.7),
                borderRadius: BorderRadius.circular(widget.borderRadius),
                // Border
                border: Border.all(
                  color: widget.isSelected
                      ? effectiveSelectedColor.withOpacity(isDark ? 0.5 : 0.4)
                      : isDark
                          ? Colors.white.withOpacity(0.15)
                          : Colors.grey.shade300,
                  width: widget.isSelected ? 1.5 : 1,
                ),
                // Glow when selected
                boxShadow: widget.isSelected
                    ? [
                        BoxShadow(
                          color: effectiveSelectedColor.withOpacity(0.2),
                          blurRadius: 12,
                          spreadRadius: -3,
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Checkmark or icon
                  if (widget.showCheckmark && widget.isSelected) ...[
                    Icon(
                      Icons.check_rounded,
                      color: widget.selectedTextColor ?? effectiveSelectedColor,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                  ] else if (widget.icon != null) ...[
                    Icon(
                      widget.icon,
                      color: widget.isSelected
                          ? (widget.selectedTextColor ?? effectiveSelectedColor)
                          : isDark
                              ? Colors.white70
                              : AppColors.lightTextSecondary,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                  ],
                  // Label
                  Text(
                    widget.label,
                    style: TextStyle(
                      color: widget.isSelected
                          ? (widget.selectedTextColor ?? effectiveSelectedColor)
                          : isDark
                              ? Colors.white
                              : AppColors.lightTextPrimary,
                      fontSize: 13,
                      fontWeight:
                          widget.isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Glass Choice Chip Group
class GlassChipGroup extends StatelessWidget {
  final List<String> options;
  final String? selected;
  final ValueChanged<String>? onSelected;
  final Map<String, IconData>? icons;
  final Color? selectedColor;
  final double spacing;
  final bool wrap;

  const GlassChipGroup({
    super.key,
    required this.options,
    this.selected,
    this.onSelected,
    this.icons,
    this.selectedColor,
    this.spacing = 8,
    this.wrap = true,
  });

  @override
  Widget build(BuildContext context) {
    final chips = options.map((option) {
      return GlassChip(
        label: option,
        isSelected: selected == option,
        onTap: () => onSelected?.call(option),
        icon: icons?[option],
        selectedColor: selectedColor,
      );
    }).toList();

    if (wrap) {
      return Wrap(
        spacing: spacing,
        runSpacing: spacing,
        children: chips,
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: chips
            .map((chip) => Padding(
                  padding: EdgeInsets.only(right: spacing),
                  child: chip,
                ))
            .toList(),
      ),
    );
  }
}

/// Glass Amount Chip (for quick amounts)
class GlassAmountChip extends StatefulWidget {
  final double amount;
  final bool isSelected;
  final VoidCallback? onTap;
  final String? prefix;

  const GlassAmountChip({
    super.key,
    required this.amount,
    this.isSelected = false,
    this.onTap,
    this.prefix = '₹',
  });

  @override
  State<GlassAmountChip> createState() => _GlassAmountChipState();
}

class _GlassAmountChipState extends State<GlassAmountChip>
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
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formatAmount(double amount) {
    if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(0)}K';
    }
    return amount.toStringAsFixed(0);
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
              HapticFeedback.selectionClick();
            },
            onTapUp: (_) => _controller.reverse(),
            onTapCancel: () => _controller.reverse(),
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: AppTheme.durationFast,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                // Background with gradient when selected
                gradient: widget.isSelected
                    ? const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: AppColors.primaryGradient,
                      )
                    : null,
                color: widget.isSelected
                    ? null
                    : isDark
                        ? Colors.white.withOpacity(0.08)
                        : Colors.white.withOpacity(0.7),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: widget.isSelected
                      ? Colors.transparent
                      : isDark
                          ? Colors.white.withOpacity(0.15)
                          : Colors.grey.shade300,
                ),
                boxShadow: widget.isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.4),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                          spreadRadius: -3,
                        ),
                      ]
                    : null,
              ),
              child: Text(
                '${widget.prefix}${_formatAmount(widget.amount)}',
                style: TextStyle(
                  color: widget.isSelected
                      ? Colors.white
                      : isDark
                          ? Colors.white
                          : AppColors.lightTextPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Glass Category Chip with color indicator
class GlassCategoryChip extends StatelessWidget {
  final String category;
  final Color categoryColor;
  final bool isSelected;
  final VoidCallback? onTap;
  final IconData? icon;

  const GlassCategoryChip({
    super.key,
    required this.category,
    required this.categoryColor,
    this.isSelected = false,
    this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap?.call();
      },
      child: AnimatedContainer(
        duration: AppTheme.durationFast,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? categoryColor.withOpacity(isDark ? 0.25 : 0.15)
              : isDark
                  ? Colors.white.withOpacity(0.08)
                  : Colors.white.withOpacity(0.7),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? categoryColor.withOpacity(0.5)
                : isDark
                    ? Colors.white.withOpacity(0.15)
                    : Colors.grey.shade300,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Color indicator
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: categoryColor,
                shape: BoxShape.circle,
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: categoryColor.withOpacity(0.5),
                          blurRadius: 6,
                          spreadRadius: -1,
                        ),
                      ]
                    : null,
              ),
            ),
            const SizedBox(width: 8),
            // Icon if provided
            if (icon != null) ...[
              Icon(
                icon,
                size: 14,
                color: isSelected
                    ? categoryColor
                    : isDark
                        ? Colors.white70
                        : AppColors.lightTextSecondary,
              ),
              const SizedBox(width: 6),
            ],
            // Label
            Text(
              category,
              style: TextStyle(
                color: isSelected
                    ? categoryColor
                    : isDark
                        ? Colors.white
                        : AppColors.lightTextPrimary,
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
