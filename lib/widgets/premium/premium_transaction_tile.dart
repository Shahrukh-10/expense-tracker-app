import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:ui';

class PremiumTransactionTile extends StatelessWidget {
  final String title;
  final double amount;
  final bool isExpense;
  final String category;
  final Color categoryColor;
  final DateTime dateTime;
  final String? paymentMethod;
  final int animationIndex;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onDelete;
  final bool isActive;

  const PremiumTransactionTile({
    super.key,
    required this.title,
    required this.amount,
    required this.isExpense,
    required this.category,
    required this.categoryColor,
    required this.dateTime,
    this.paymentMethod,
    this.animationIndex = 0,
    this.onTap,
    this.onLongPress,
    this.onDelete,
    this.isActive = true,
  });

  IconData get _categoryIcon {
    switch (category.toLowerCase()) {
      case 'food':
        return Icons.restaurant_rounded;
      case 'transport':
        return Icons.directions_car_rounded;
      case 'shopping':
        return Icons.shopping_bag_rounded;
      case 'entertainment':
        return Icons.movie_rounded;
      case 'bills':
        return Icons.receipt_long_rounded;
      case 'medical':
        return Icons.medical_services_rounded;
      case 'salary':
        return Icons.account_balance_wallet_rounded;
      case 'groceries':
        return Icons.local_grocery_store_rounded;
      case 'education':
        return Icons.school_rounded;
      case 'investment':
        return Icons.trending_up_rounded;
      default:
        return Icons.attach_money_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final amountColor =
        isExpense ? const Color(0xFFFF6B6B) : const Color(0xFF00B894);
    final formattedAmount = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 2,
    ).format(amount);
    final formattedDate = DateFormat('d MMM, h:mm a').format(dateTime);
    final accountShort = paymentMethod ?? '';

    return Opacity(
      opacity: isActive ? 1.0 : 0.45,
      child: GestureDetector(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Container(
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withOpacity(0.06)
                : Colors.white.withOpacity(0.75),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark
                  ? Colors.white.withOpacity(0.1)
                  : Colors.white.withOpacity(0.8),
            ),
            boxShadow: [
              BoxShadow(
                color: categoryColor.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    // Category Icon Circle
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: categoryColor.withOpacity(0.15),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: categoryColor.withOpacity(0.3),
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        _categoryIcon,
                        color: categoryColor,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Middle: Title + Category + Date + Account
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title row
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  title.isNotEmpty ? title : category,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? Colors.white
                                        : const Color(0xFF1a1a2e),
                                    decoration: isActive
                                        ? null
                                        : TextDecoration.lineThrough,
                                    decorationColor: isDark
                                        ? Colors.white54
                                        : Colors.black45,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                              if (!isActive)
                                Container(
                                  margin: const EdgeInsets.only(left: 6),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text(
                                    'Inactive',
                                    style: TextStyle(
                                      fontSize: 9,
                                      color: Colors.grey,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          // Category + Payment Method
                          Text(
                            accountShort.isNotEmpty
                                ? '$category • $accountShort'
                                : category,
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? Colors.white.withOpacity(0.55)
                                  : Colors.black.withOpacity(0.5),
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                          const SizedBox(height: 5),
                          // Date row
                          Row(
                            children: [
                              Icon(
                                Icons.schedule_rounded,
                                size: 10,
                                color: isDark
                                    ? Colors.white.withOpacity(0.35)
                                    : Colors.black.withOpacity(0.35),
                              ),
                              const SizedBox(width: 3),
                              Text(
                                formattedDate,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark
                                      ? Colors.white.withOpacity(0.4)
                                      : Colors.black.withOpacity(0.4),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Right: Amount + Debited/Credited badge
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${isExpense ? '-' : '+'}$formattedAmount',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: amountColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: amountColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: amountColor.withOpacity(0.25),
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            isExpense ? 'Debited' : 'Credited',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: amountColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
