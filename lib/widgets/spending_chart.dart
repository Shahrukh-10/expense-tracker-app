import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:math' as math;
import 'dart:ui' as ui;
import '../models/expense_model.dart';

// Donut/Pie Chart Widget
class CategoryPieChart extends StatefulWidget {
  final Map<String, double> categoryData;
  final double size;
  final bool showLegend;
  final bool animate;
  
  const CategoryPieChart({
    Key? key,
    required this.categoryData,
    this.size = 200,
    this.showLegend = true,
    this.animate = true,
  }) : super(key: key);

  @override
  State<CategoryPieChart> createState() => _CategoryPieChartState();
}

class _CategoryPieChartState extends State<CategoryPieChart> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    if (widget.animate) {
      _controller.forward();
    } else {
      _controller.value = 1.0;
    }
  }
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _getCategoryColor(String category, int index) {
    final colors = [
      const Color(0xFFF59E0B), // Food - Amber
      const Color(0xFF8B5CF6), // Shopping - Purple
      const Color(0xFF3B82F6), // Transport - Blue
      const Color(0xFFEF4444), // Bills - Red
      const Color(0xFFEC4899), // Entertainment - Pink
      const Color(0xFF10B981), // Health - Green
      const Color(0xFF06B6D4), // Education - Cyan
      const Color(0xFF6366F1), // Transfer - Indigo
      const Color(0xFF6B7280), // Other - Gray
    ];
    
    switch (category.toLowerCase()) {
      case 'food': case 'food & dining': return colors[0];
      case 'shopping': return colors[1];
      case 'transport': case 'transportation': return colors[2];
      case 'bills': case 'utilities': return colors[3];
      case 'entertainment': return colors[4];
      case 'health': case 'medical': return colors[5];
      case 'education': return colors[6];
      case 'transfer': return colors[7];
      default: return colors[index % colors.length];
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    if (widget.categoryData.isEmpty) {
      return const SizedBox.shrink();
    }
    
    final sortedData = widget.categoryData.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = sortedData.fold(0.0, (sum, e) => sum + e.value);
    
    return Column(
      children: [
        // Chart
        AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            return SizedBox(
              width: widget.size,
              height: widget.size,
              child: CustomPaint(
                painter: _DonutChartPainter(
                  data: sortedData,
                  total: total,
                  animationValue: _animation.value,
                  isDark: isDark,
                  getColor: _getCategoryColor,
                ),
              ),
            );
          },
        ),
        
        // Legend
        if (widget.showLegend) ...[
          const SizedBox(height: 20),
          ...sortedData.take(6).toList().asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            final percentage = (item.value / total * 100).toStringAsFixed(1);
            final color = _getCategoryColor(item.key, index);
            
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item.key,
                      style: TextStyle(
                        color: isDark ? Colors.white70 : const Color(0xFF4B5563),
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Text(
                    '$percentage%',
                    style: TextStyle(
                      color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '₹${NumberFormat.compact().format(item.value)}',
                    style: TextStyle(
                      color: isDark ? Colors.white : const Color(0xFF1F2937),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ],
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  final List<MapEntry<String, double>> data;
  final double total;
  final double animationValue;
  final bool isDark;
  final Color Function(String, int) getColor;
  
  _DonutChartPainter({
    required this.data,
    required this.total,
    required this.animationValue,
    required this.isDark,
    required this.getColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;
    
    double startAngle = -math.pi / 2;
    
    for (var i = 0; i < data.length; i++) {
      final sweepAngle = (data[i].value / total) * 2 * math.pi * animationValue;
      final color = getColor(data[i].key, i);
      
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 28
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - 16),
        startAngle,
        sweepAngle,
        false,
        paint,
      );

      startAngle += sweepAngle;
    }

    // Center circle
    final centerPaint = Paint()
      ..color = isDark ? const Color(0xFF1E1E30) : Colors.white
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(center, radius - 42, centerPaint);
    
    // Center text
    final textPainter = TextPainter(
      text: TextSpan(
        text: '₹${NumberFormat.compact().format(total)}',
        style: TextStyle(
          color: isDark ? Colors.white : const Color(0xFF1F2937),
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      center - Offset(textPainter.width / 2, textPainter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}

// Line Chart for trends
class TrendLineChart extends StatefulWidget {
  final List<TrendDataPoint> data;
  final double height;
  final bool showLabels;
  final Color lineColor;
  final bool animate;
  
  const TrendLineChart({
    Key? key,
    required this.data,
    this.height = 200,
    this.showLabels = true,
    this.lineColor = const Color(0xFF667EEA),
    this.animate = true,
  }) : super(key: key);

  @override
  State<TrendLineChart> createState() => _TrendLineChartState();
}

class _TrendLineChartState extends State<TrendLineChart> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    if (widget.animate) {
      _controller.forward();
    } else {
      _controller.value = 1.0;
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
    final isDark = theme.brightness == Brightness.dark;
    
    if (widget.data.isEmpty) {
      return const SizedBox.shrink();
    }
    
    return Column(
      children: [
        AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            return SizedBox(
              height: widget.height,
              child: CustomPaint(
                size: Size.infinite,
                painter: _LineChartPainter(
                  data: widget.data,
                  animationValue: _animation.value,
                  isDark: isDark,
                  lineColor: widget.lineColor,
                ),
              ),
            );
          },
        ),
        if (widget.showLabels) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.data.first.label,
                style: TextStyle(
                  color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                  fontSize: 11,
                ),
              ),
              Text(
                widget.data.last.label,
                style: TextStyle(
                  color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _LineChartPainter extends CustomPainter {
  final List<TrendDataPoint> data;
  final double animationValue;
  final bool isDark;
  final Color lineColor;
  
  _LineChartPainter({
    required this.data,
    required this.animationValue,
    required this.isDark,
    required this.lineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;
    
    final maxValue = data.map((e) => e.value).reduce(math.max);
    final minValue = data.map((e) => e.value).reduce(math.min);
    final range = maxValue - minValue;
    
    // Draw grid lines
    final gridPaint = Paint()
      ..color = (isDark ? Colors.white : Colors.black).withOpacity(0.05)
      ..strokeWidth = 1;
    
    for (var i = 0; i <= 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    
    // Calculate points
    final points = <Offset>[];
    for (var i = 0; i < data.length; i++) {
      final x = i * size.width / (data.length - 1);
      final normalizedValue = range > 0 ? (data[i].value - minValue) / range : 0.5;
      final y = size.height - (normalizedValue * size.height * 0.8 + size.height * 0.1);
      points.add(Offset(x, y * animationValue + size.height * (1 - animationValue)));
    }
    
    // Draw gradient fill
    if (points.length >= 2) {
      final fillPath = Path()
        ..moveTo(points.first.dx, size.height)
        ..lineTo(points.first.dx, points.first.dy);
      
      for (var i = 1; i < points.length; i++) {
        fillPath.lineTo(points[i].dx, points[i].dy);
      }
      
      fillPath
        ..lineTo(points.last.dx, size.height)
        ..close();
      
      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            lineColor.withOpacity(0.3 * animationValue),
            lineColor.withOpacity(0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
      
      canvas.drawPath(fillPath, fillPaint);
    }
    
    // Draw line
    if (points.length >= 2) {
      final linePath = Path()..moveTo(points.first.dx, points.first.dy);
      
      for (var i = 1; i < points.length; i++) {
        linePath.lineTo(points[i].dx, points[i].dy);
      }
      
      final linePaint = Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      
      canvas.drawPath(linePath, linePaint);
    }
    
    // Draw points
    for (var point in points) {
      canvas.drawCircle(
        point,
        4,
        Paint()..color = lineColor,
      );
      canvas.drawCircle(
        point,
        2,
        Paint()..color = Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}

// Bar Chart for comparing
class ComparisonBarChart extends StatefulWidget {
  final List<BarChartData> data;
  final double height;
  final bool animate;
  
  const ComparisonBarChart({
    Key? key,
    required this.data,
    this.height = 200,
    this.animate = true,
  }) : super(key: key);

  @override
  State<ComparisonBarChart> createState() => _ComparisonBarChartState();
}

class _ComparisonBarChartState extends State<ComparisonBarChart> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    if (widget.animate) {
      _controller.forward();
    } else {
      _controller.value = 1.0;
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
    final isDark = theme.brightness == Brightness.dark;
    
    if (widget.data.isEmpty) {
      return const SizedBox.shrink();
    }
    
    final maxValue = widget.data.map((e) => e.value).reduce(math.max);
    
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return SizedBox(
          height: widget.height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: widget.data.map((item) {
              final barHeight = maxValue > 0 
                  ? (item.value / maxValue) * (widget.height - 30) * _animation.value 
                  : 0.0;
              
              return Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      '₹${NumberFormat.compact().format(item.value)}',
                      style: TextStyle(
                        color: isDark ? Colors.white70 : const Color(0xFF374151),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: barHeight.clamp(4.0, widget.height - 30),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            item.color ?? const Color(0xFF667EEA),
                            (item.color ?? const Color(0xFF667EEA)).withOpacity(0.7),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: [
                          BoxShadow(
                            color: (item.color ?? const Color(0xFF667EEA)).withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.label,
                      style: TextStyle(
                        color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
}

// Data models
class TrendDataPoint {
  final String label;
  final double value;
  final DateTime? date;
  
  TrendDataPoint({
    required this.label,
    required this.value,
    this.date,
  });
}

class BarChartData {
  final String label;
  final double value;
  final Color? color;
  
  BarChartData({
    required this.label,
    required this.value,
    this.color,
  });
}

// Helper function to generate trend data from expenses
List<TrendDataPoint> generateDailyTrend(List<Expense> expenses, int days) {
  final now = DateTime.now();
  final data = <TrendDataPoint>[];
  
  for (var i = days - 1; i >= 0; i--) {
    final date = now.subtract(Duration(days: i));
    final dayExpenses = expenses.where((e) =>
        e.date.year == date.year &&
        e.date.month == date.month &&
        e.date.day == date.day &&
        e.isDebit);
    final total = dayExpenses.fold(0.0, (sum, e) => sum + e.amount);
    
    data.add(TrendDataPoint(
      label: DateFormat('MMM d').format(date),
      value: total,
      date: date,
    ));
  }
  
  return data;
}

List<TrendDataPoint> generateMonthlyTrend(List<Expense> expenses, int months) {
  final now = DateTime.now();
  final data = <TrendDataPoint>[];
  
  for (var i = months - 1; i >= 0; i--) {
    final date = DateTime(now.year, now.month - i, 1);
    final monthExpenses = expenses.where((e) =>
        e.date.year == date.year &&
        e.date.month == date.month &&
        e.isDebit);
    final total = monthExpenses.fold(0.0, (sum, e) => sum + e.amount);
    
    data.add(TrendDataPoint(
      label: DateFormat('MMM').format(date),
      value: total,
      date: date,
    ));
  }
  
  return data;
}

List<BarChartData> generateMonthlyComparison(List<Expense> expenses, int months) {
  final now = DateTime.now();
  final data = <BarChartData>[];
  
  final colors = [
    const Color(0xFF667EEA),
    const Color(0xFF764BA2),
    const Color(0xFF8B5CF6),
    const Color(0xFF3B82F6),
    const Color(0xFF10B981),
    const Color(0xFFF59E0B),
  ];
  
  for (var i = months - 1; i >= 0; i--) {
    final date = DateTime(now.year, now.month - i, 1);
    final monthExpenses = expenses.where((e) =>
        e.date.year == date.year &&
        e.date.month == date.month &&
        e.isDebit);
    final total = monthExpenses.fold(0.0, (sum, e) => sum + e.amount);
    
    data.add(BarChartData(
      label: DateFormat('MMM').format(date),
      value: total,
      color: colors[(months - 1 - i) % colors.length],
    ));
  }
  
  return data;
}

Map<String, double> generateCategoryBreakdown(List<Expense> expenses) {
  final breakdown = <String, double>{};
  
  for (var expense in expenses) {
    if (expense.isDebit) {
      breakdown[expense.category] = (breakdown[expense.category] ?? 0) + expense.amount;
    }
  }
  
  return breakdown;
}
