import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Animated number with smooth count-up effect (no falling animation)
class AnimatedNumber extends StatefulWidget {
  final double value;
  final TextStyle? style;
  final String prefix;
  final String suffix;
  final Duration duration;
  final int decimalPlaces;
  final bool showCurrency;
  final String currencySymbol;
  final String locale;
  final Curve curve;
  
  const AnimatedNumber({
    Key? key,
    required this.value,
    this.style,
    this.prefix = '',
    this.suffix = '',
    this.duration = const Duration(milliseconds: 2000),
    this.decimalPlaces = 0,
    this.showCurrency = true,
    this.currencySymbol = '₹',
    this.locale = 'en_IN',
    this.curve = Curves.easeOutCubic,
  }) : super(key: key);

  @override
  State<AnimatedNumber> createState() => _AnimatedNumberState();
}

class _AnimatedNumberState extends State<AnimatedNumber> with SingleTickerProviderStateMixin {
  late AnimationController _countController;
  late Animation<double> _countAnimation;
  double _previousValue = 0;

  @override
  void initState() {
    super.initState();
    
    // Smooth count-up animation controller
    _countController = AnimationController(duration: widget.duration, vsync: this);
    _countAnimation = Tween<double>(begin: 0, end: widget.value).animate(
      CurvedAnimation(parent: _countController, curve: widget.curve),
    );
    
    // Start smooth count-up animation
    _countController.forward();
  }

  @override
  void didUpdateWidget(AnimatedNumber oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _previousValue = oldWidget.value;
      _countAnimation = Tween<double>(begin: _previousValue, end: widget.value).animate(
        CurvedAnimation(parent: _countController, curve: widget.curve),
      );
      _countController.reset();
      _countController.forward();
    }
  }

  @override
  void dispose() {
    _countController.dispose();
    super.dispose();
  }

  String _formatNumber(double value) {
    if (widget.showCurrency) {
      final formatter = NumberFormat.currency(
        locale: widget.locale,
        symbol: widget.currencySymbol,
        decimalDigits: value % 1 == 0 ? 0 : widget.decimalPlaces,
      );
      return formatter.format(value);
    } else {
      final formatter = NumberFormat.decimalPattern(widget.locale);
      if (widget.decimalPlaces > 0) {
        return value.toStringAsFixed(widget.decimalPlaces);
      }
      return formatter.format(value.round());
    }
  }

  @override
  Widget build(BuildContext context) {
    final defaultStyle = Theme.of(context).textTheme.headlineMedium?.copyWith(
      fontWeight: FontWeight.bold,
    );
    
    return AnimatedBuilder(
      animation: _countAnimation,
      builder: (context, child) {
        return Text(
          '${widget.prefix}${_formatNumber(_countAnimation.value)}${widget.suffix}',
          style: widget.style ?? defaultStyle,
        );
      },
    );
  }
}

/// Large animated amount display (for totals, balances) - smooth count-up
class AnimatedAmount extends StatelessWidget {
  final double amount;
  final bool isPositive;
  final TextStyle? style;
  final Duration duration;
  
  const AnimatedAmount({
    Key? key,
    required this.amount,
    this.isPositive = true,
    this.style,
    this.duration = const Duration(milliseconds: 2000),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final defaultStyle = TextStyle(
      fontSize: 36,
      fontWeight: FontWeight.bold,
      color: isPositive ? const Color(0xFF10B981) : const Color(0xFFEF4444),
      letterSpacing: -1,
    );
    
    return AnimatedNumber(
      value: amount.abs(),
      prefix: isPositive ? '+' : '-',
      style: style ?? defaultStyle,
      duration: duration,
      showCurrency: true,
    );
  }
}

/// Compact animated stat number
class AnimatedStat extends StatelessWidget {
  final double value;
  final String label;
  final Color? color;
  final IconData? icon;
  final bool isDark;
  
  const AnimatedStat({
    Key? key,
    required this.value,
    required this.label,
    this.color,
    this.icon,
    this.isDark = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final accentColor = color ?? const Color(0xFF667EEA);
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E30) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFE5E7EB),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withOpacity(0.2) : Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: accentColor, size: 14),
                ),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: TextStyle(
                  color: isDark ? Colors.white60 : const Color(0xFF6B7280),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AnimatedNumber(
            value: value,
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF1F2937),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            duration: const Duration(milliseconds: 1500),
          ),
        ],
      ),
    );
  }
}
