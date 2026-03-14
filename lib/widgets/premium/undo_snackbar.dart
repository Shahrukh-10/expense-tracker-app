import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';

/// Premium glass undo snackbar with countdown
class UndoSnackBar extends StatefulWidget {
  final String message;
  final VoidCallback onUndo;
  final Duration duration;
  final IconData? icon;

  const UndoSnackBar({
    super.key,
    required this.message,
    required this.onUndo,
    this.duration = const Duration(seconds: 5),
    this.icon,
  });

  @override
  State<UndoSnackBar> createState() => _UndoSnackBarState();

  /// Show the undo snackbar
  static void show({
    required BuildContext context,
    required String message,
    required VoidCallback onUndo,
    Duration duration = const Duration(seconds: 5),
    IconData? icon,
  }) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    scaffoldMessenger.showSnackBar(
      SnackBar(
        content: _UndoSnackBarContent(
          message: message,
          onUndo: () {
            scaffoldMessenger.hideCurrentSnackBar();
            HapticFeedback.mediumImpact();
            onUndo();
          },
          duration: duration,
          icon: icon,
          isDark: isDark,
        ),
        duration: duration,
        backgroundColor: Colors.transparent,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(20),
        padding: EdgeInsets.zero,
        dismissDirection: DismissDirection.horizontal,
      ),
    );
  }
}

class _UndoSnackBarState extends State<UndoSnackBar> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return _UndoSnackBarContent(
      message: widget.message,
      onUndo: widget.onUndo,
      duration: widget.duration,
      icon: widget.icon,
      isDark: isDark,
    );
  }
}

class _UndoSnackBarContent extends StatefulWidget {
  final String message;
  final VoidCallback onUndo;
  final Duration duration;
  final IconData? icon;
  final bool isDark;

  const _UndoSnackBarContent({
    required this.message,
    required this.onUndo,
    required this.duration,
    this.icon,
    required this.isDark,
  });

  @override
  State<_UndoSnackBarContent> createState() => _UndoSnackBarContentState();
}

class _UndoSnackBarContentState extends State<_UndoSnackBarContent>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.radiusLG),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: widget.isDark
                ? AppColors.darkSurfaceElevated.withOpacity(0.95)
                : AppColors.lightSurface.withOpacity(0.95),
            borderRadius: BorderRadius.circular(AppTheme.radiusLG),
            border: Border.all(
              color: widget.isDark
                  ? Colors.white.withOpacity(0.1)
                  : Colors.grey.shade200,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 20,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              // Icon
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.danger.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  widget.icon ?? Icons.delete_rounded,
                  color: AppColors.danger,
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              
              // Message
              Expanded(
                child: Text(
                  widget.message,
                  style: TextStyle(
                    color: widget.isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              
              const SizedBox(width: 8),
              
              // Undo button with countdown
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  final remaining = widget.duration.inSeconds -
                      (widget.duration.inSeconds * _controller.value).floor();
                  
                  return GestureDetector(
                    onTap: widget.onUndo,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: AppColors.primaryGradient,
                        ),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.undo_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Undo ($remaining)',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Simple success snackbar
class SuccessSnackBar {
  static void show({
    required BuildContext context,
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: _StatusSnackBarContent(
          message: message,
          icon: Icons.check_circle_rounded,
          color: AppColors.success,
          isDark: isDark,
        ),
        duration: duration,
        backgroundColor: Colors.transparent,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(20),
        padding: EdgeInsets.zero,
      ),
    );
  }
}

/// Simple error snackbar
class ErrorSnackBar {
  static void show({
    required BuildContext context,
    required String message,
    VoidCallback? onRetry,
    Duration duration = const Duration(seconds: 4),
  }) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: _StatusSnackBarContent(
          message: message,
          icon: Icons.error_rounded,
          color: AppColors.danger,
          isDark: isDark,
          actionText: onRetry != null ? 'Retry' : null,
          onAction: onRetry,
        ),
        duration: duration,
        backgroundColor: Colors.transparent,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(20),
        padding: EdgeInsets.zero,
      ),
    );
  }
}

/// Info snackbar
class InfoSnackBar {
  static void show({
    required BuildContext context,
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: _StatusSnackBarContent(
          message: message,
          icon: Icons.info_rounded,
          color: AppColors.info,
          isDark: isDark,
        ),
        duration: duration,
        backgroundColor: Colors.transparent,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(20),
        padding: EdgeInsets.zero,
      ),
    );
  }
}

class _StatusSnackBarContent extends StatelessWidget {
  final String message;
  final IconData icon;
  final Color color;
  final bool isDark;
  final String? actionText;
  final VoidCallback? onAction;

  const _StatusSnackBarContent({
    required this.message,
    required this.icon,
    required this.color,
    required this.isDark,
    this.actionText,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.radiusLG),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkSurfaceElevated.withOpacity(0.95)
                : AppColors.lightSurface.withOpacity(0.95),
            borderRadius: BorderRadius.circular(AppTheme.radiusLG),
            border: Border.all(
              color: color.withOpacity(0.3),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              // Icon
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              
              // Message
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              
              // Action button
              if (actionText != null && onAction != null) ...[
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: onAction,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      actionText!,
                      style: TextStyle(
                        color: color,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
