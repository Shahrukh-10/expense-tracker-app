import 'dart:ui';
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';

/// Premium Glass Bottom Sheet
class GlassBottomSheet extends StatelessWidget {
  final Widget child;
  final String? title;
  final IconData? titleIcon;
  final Widget? leading;
  final List<Widget>? actions;
  final double initialChildSize;
  final double minChildSize;
  final double maxChildSize;
  final bool snap;
  final List<double>? snapSizes;
  final bool showDragHandle;
  final bool enableDrag;
  final Color? backgroundColor;
  final EdgeInsetsGeometry? padding;

  const GlassBottomSheet({
    super.key,
    required this.child,
    this.title,
    this.titleIcon,
    this.leading,
    this.actions,
    this.initialChildSize = 0.5,
    this.minChildSize = 0.25,
    this.maxChildSize = 0.9,
    this.snap = true,
    this.snapSizes,
    this.showDragHandle = true,
    this.enableDrag = true,
    this.backgroundColor,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return DraggableScrollableSheet(
      initialChildSize: initialChildSize,
      minChildSize: minChildSize,
      maxChildSize: maxChildSize,
      snap: snap,
      snapSizes: snapSizes,
      builder: (context, scrollController) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppTheme.radius2XL),
          ),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              decoration: BoxDecoration(
                color: backgroundColor ??
                    (isDark
                        ? AppColors.darkSurface.withOpacity(0.95)
                        : AppColors.lightSurface.withOpacity(0.95)),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppTheme.radius2XL),
                ),
                border: Border(
                  top: BorderSide(
                    color: isDark
                        ? Colors.white.withOpacity(0.15)
                        : Colors.grey.shade200,
                    width: 1,
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: isDark
                        ? Colors.black.withOpacity(0.3)
                        : Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Drag handle
                  if (showDragHandle) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withOpacity(0.3)
                            : Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  
                  // Header
                  if (title != null || leading != null || actions != null)
                    _buildHeader(context, isDark),
                  
                  // Content
                  Expanded(
                    child: Padding(
                      padding: padding ?? EdgeInsets.zero,
                      child: SingleChildScrollView(
                        controller: scrollController,
                        physics: enableDrag
                            ? const ClampingScrollPhysics()
                            : const NeverScrollableScrollPhysics(),
                        child: child,
                      ),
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

  Widget _buildHeader(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: 12),
          ],
          if (title != null)
            Expanded(
              child: Row(
                children: [
                  if (titleIcon != null) ...[
                    Icon(
                      titleIcon,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                  ],
                  Text(
                    title!,
                    style: TextStyle(
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          if (actions != null) ...actions!,
        ],
      ),
    );
  }

  /// Show glass bottom sheet
  static Future<T?> show<T>({
    required BuildContext context,
    required Widget child,
    String? title,
    IconData? titleIcon,
    Widget? leading,
    List<Widget>? actions,
    double initialChildSize = 0.5,
    double minChildSize = 0.25,
    double maxChildSize = 0.9,
    bool snap = true,
    List<double>? snapSizes,
    bool showDragHandle = true,
    bool enableDrag = true,
    bool isDismissible = true,
    bool enableDrag2 = true,
    Color? backgroundColor,
    Color? barrierColor,
    EdgeInsetsGeometry? padding,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      isDismissible: isDismissible,
      enableDrag: enableDrag2,
      backgroundColor: Colors.transparent,
      barrierColor: barrierColor ?? Colors.black.withOpacity(0.5),
      builder: (context) => GlassBottomSheet(
        title: title,
        titleIcon: titleIcon,
        leading: leading,
        actions: actions,
        initialChildSize: initialChildSize,
        minChildSize: minChildSize,
        maxChildSize: maxChildSize,
        snap: snap,
        snapSizes: snapSizes,
        showDragHandle: showDragHandle,
        enableDrag: enableDrag,
        backgroundColor: backgroundColor,
        padding: padding,
        child: child,
      ),
    );
  }
}

/// Simple glass modal bottom sheet (non-draggable)
class GlassModal extends StatelessWidget {
  final Widget child;
  final String? title;
  final IconData? titleIcon;
  final VoidCallback? onClose;
  final EdgeInsetsGeometry? padding;
  final bool showCloseButton;

  const GlassModal({
    super.key,
    required this.child,
    this.title,
    this.titleIcon,
    this.onClose,
    this.padding,
    this.showCloseButton = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppTheme.radius2XL),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkSurface.withOpacity(0.95)
                : AppColors.lightSurface.withOpacity(0.95),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppTheme.radius2XL),
            ),
            border: Border(
              top: BorderSide(
                color: isDark
                    ? Colors.white.withOpacity(0.15)
                    : Colors.grey.shade200,
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Drag handle
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withOpacity(0.3)
                        : Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Header
                if (title != null || showCloseButton)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        if (titleIcon != null) ...[
                          Icon(
                            titleIcon,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary,
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                        ],
                        if (title != null)
                          Expanded(
                            child: Text(
                              title!,
                              style: TextStyle(
                                color: isDark
                                    ? AppColors.darkTextPrimary
                                    : AppColors.lightTextPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        if (showCloseButton)
                          GestureDetector(
                            onTap: onClose ?? () => Navigator.pop(context),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.white.withOpacity(0.1)
                                    : Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.close_rounded,
                                color: isDark
                                    ? Colors.white70
                                    : Colors.grey.shade600,
                                size: 20,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                
                const SizedBox(height: 16),
                
                // Content
                Padding(
                  padding: padding ??
                      const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: child,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Show glass modal
  static Future<T?> show<T>({
    required BuildContext context,
    required Widget child,
    String? title,
    IconData? titleIcon,
    VoidCallback? onClose,
    EdgeInsetsGeometry? padding,
    bool showCloseButton = true,
    bool isDismissible = true,
    bool enableDrag = true,
    Color? barrierColor,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      backgroundColor: Colors.transparent,
      barrierColor: barrierColor ?? Colors.black.withOpacity(0.5),
      builder: (context) => GlassModal(
        title: title,
        titleIcon: titleIcon,
        onClose: onClose,
        padding: padding,
        showCloseButton: showCloseButton,
        child: child,
      ),
    );
  }
}

/// Glass Action Sheet
class GlassActionSheet extends StatelessWidget {
  final String? title;
  final String? message;
  final List<GlassActionSheetItem> actions;
  final String? cancelText;
  final VoidCallback? onCancel;

  const GlassActionSheet({
    super.key,
    this.title,
    this.message,
    required this.actions,
    this.cancelText,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppTheme.radius2XL),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkSurface.withOpacity(0.95)
                : AppColors.lightSurface.withOpacity(0.95),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppTheme.radius2XL),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Drag handle
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withOpacity(0.3)
                        : Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                
                // Title and message
                if (title != null || message != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        if (title != null)
                          Text(
                            title!,
                            style: TextStyle(
                              color: isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.lightTextPrimary,
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        if (message != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            message!,
                            style: TextStyle(
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                
                // Actions
                ...actions.map((action) => _buildActionItem(context, action, isDark)),
                
                // Cancel button
                if (cancelText != null || onCancel != null) ...[
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      width: double.infinity,
                      height: 1,
                      color: isDark
                          ? Colors.white.withOpacity(0.1)
                          : Colors.grey.shade200,
                    ),
                  ),
                  _buildCancelItem(context, isDark),
                ],
                
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionItem(
    BuildContext context,
    GlassActionSheetItem action,
    bool isDark,
  ) {
    final textColor = action.isDestructive
        ? AppColors.danger
        : isDark
            ? AppColors.darkTextPrimary
            : AppColors.lightTextPrimary;
    
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.pop(context);
          action.onTap?.call();
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (action.icon != null) ...[
                Icon(
                  action.icon,
                  color: textColor,
                  size: 20,
                ),
                const SizedBox(width: 10),
              ],
              Text(
                action.title,
                style: TextStyle(
                  color: textColor,
                  fontSize: 16,
                  fontWeight: action.isDestructive ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCancelItem(BuildContext context, bool isDark) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.pop(context);
          onCancel?.call();
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          child: Text(
            cancelText ?? 'Cancel',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  /// Show glass action sheet
  static Future<void> show({
    required BuildContext context,
    String? title,
    String? message,
    required List<GlassActionSheetItem> actions,
    String? cancelText,
    VoidCallback? onCancel,
    bool isDismissible = true,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: isDismissible,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.5),
      builder: (context) => GlassActionSheet(
        title: title,
        message: message,
        actions: actions,
        cancelText: cancelText,
        onCancel: onCancel,
      ),
    );
  }
}

/// Action sheet item
class GlassActionSheetItem {
  final String title;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool isDestructive;

  const GlassActionSheetItem({
    required this.title,
    this.icon,
    this.onTap,
    this.isDestructive = false,
  });
}
