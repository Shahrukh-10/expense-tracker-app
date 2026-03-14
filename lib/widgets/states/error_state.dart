import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../glass/glass_button.dart';

/// Friendly error state widget
class ErrorState extends StatelessWidget {
  final String title;
  final String? description;
  final String? errorCode;
  final String? retryText;
  final VoidCallback? onRetry;
  final String? secondaryActionText;
  final VoidCallback? onSecondaryAction;
  final ErrorStateType type;
  final bool showIcon;

  const ErrorState({
    super.key,
    required this.title,
    this.description,
    this.errorCode,
    this.retryText,
    this.onRetry,
    this.secondaryActionText,
    this.onSecondaryAction,
    this.type = ErrorStateType.general,
    this.showIcon = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon
            if (showIcon)
              _buildIcon(isDark).animate()
                  .shake(duration: 500.ms, hz: 2)
                  .then()
                  .fadeIn(duration: 300.ms),
            
            if (showIcon) const SizedBox(height: 28),
            
            // Title
            Text(
              title,
              style: TextStyle(
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ).animate(delay: 100.ms).fadeIn(duration: 400.ms).slideY(begin: 0.2),
            
            // Description
            if (description != null) ...[
              const SizedBox(height: 12),
              Text(
                description!,
                style: TextStyle(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                  fontSize: 14,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ).animate(delay: 200.ms).fadeIn(duration: 400.ms).slideY(begin: 0.2),
            ],
            
            // Error code
            if (errorCode != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withOpacity(0.05)
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Error: $errorCode',
                  style: TextStyle(
                    color: isDark
                        ? AppColors.darkTextTertiary
                        : AppColors.lightTextTertiary,
                    fontSize: 12,
                    fontFamily: 'monospace',
                  ),
                ),
              ).animate(delay: 300.ms).fadeIn(duration: 400.ms),
            ],
            
            // Actions
            const SizedBox(height: 28),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Retry button
                if (retryText != null && onRetry != null)
                  GlassButton(
                    text: retryText!,
                    onPressed: onRetry,
                    leadingIcon: Icons.refresh_rounded,
                    gradientColors: AppColors.primaryGradient,
                  ).animate(delay: 400.ms)
                      .fadeIn(duration: 400.ms)
                      .scale(begin: const Offset(0.9, 0.9)),
                
                if (retryText != null && secondaryActionText != null)
                  const SizedBox(width: 12),
                
                // Secondary action
                if (secondaryActionText != null && onSecondaryAction != null)
                  TextButton(
                    onPressed: onSecondaryAction,
                    child: Text(
                      secondaryActionText!,
                      style: TextStyle(
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                    ),
                  ).animate(delay: 500.ms).fadeIn(duration: 400.ms),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon(bool isDark) {
    final color = _getTypeColor();
    
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        gradient: RadialGradient(
          colors: [
            color.withOpacity(0.2),
            color.withOpacity(0.05),
          ],
        ),
        shape: BoxShape.circle,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer ring
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: color.withOpacity(0.3),
                width: 2,
              ),
            ),
          ),
          // Icon
          Icon(
            _getTypeIcon(),
            color: color,
            size: 48,
          ),
        ],
      ),
    );
  }

  IconData _getTypeIcon() {
    switch (type) {
      case ErrorStateType.network:
        return Icons.wifi_off_rounded;
      case ErrorStateType.server:
        return Icons.cloud_off_rounded;
      case ErrorStateType.permission:
        return Icons.lock_outline_rounded;
      case ErrorStateType.notFound:
        return Icons.search_off_rounded;
      case ErrorStateType.timeout:
        return Icons.timer_off_rounded;
      case ErrorStateType.general:
      default:
        return Icons.error_outline_rounded;
    }
  }

  Color _getTypeColor() {
    switch (type) {
      case ErrorStateType.permission:
        return AppColors.warning;
      case ErrorStateType.notFound:
        return AppColors.info;
      default:
        return AppColors.danger;
    }
  }
}

enum ErrorStateType {
  general,
  network,
  server,
  permission,
  notFound,
  timeout,
}

/// Network error state
class NetworkErrorState extends StatelessWidget {
  final VoidCallback? onRetry;

  const NetworkErrorState({
    super.key,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return ErrorState(
      title: 'No Internet Connection',
      description: 'Please check your network settings and try again.',
      type: ErrorStateType.network,
      retryText: 'Try Again',
      onRetry: onRetry,
    );
  }
}

/// Server error state
class ServerErrorState extends StatelessWidget {
  final VoidCallback? onRetry;
  final String? errorCode;

  const ServerErrorState({
    super.key,
    this.onRetry,
    this.errorCode,
  });

  @override
  Widget build(BuildContext context) {
    return ErrorState(
      title: 'Something Went Wrong',
      description: 'We\'re having trouble connecting to our servers. Please try again in a moment.',
      errorCode: errorCode,
      type: ErrorStateType.server,
      retryText: 'Retry',
      onRetry: onRetry,
    );
  }
}

/// Permission denied state
class PermissionDeniedState extends StatelessWidget {
  final String permission;
  final VoidCallback? onRequestPermission;

  const PermissionDeniedState({
    super.key,
    required this.permission,
    this.onRequestPermission,
  });

  @override
  Widget build(BuildContext context) {
    return ErrorState(
      title: 'Permission Required',
      description: '$permission permission is needed for this feature to work properly.',
      type: ErrorStateType.permission,
      retryText: 'Grant Permission',
      onRetry: onRequestPermission,
      secondaryActionText: 'Maybe Later',
      onSecondaryAction: () => Navigator.of(context).pop(),
    );
  }
}

/// SMS permission error specifically
class SMSPermissionErrorState extends StatelessWidget {
  final VoidCallback? onRequestPermission;

  const SMSPermissionErrorState({
    super.key,
    this.onRequestPermission,
  });

  @override
  Widget build(BuildContext context) {
    return ErrorState(
      title: 'SMS Permission Needed',
      description: 'Grant SMS permission to automatically detect and track transactions from bank messages.',
      type: ErrorStateType.permission,
      retryText: 'Enable SMS Access',
      onRetry: onRequestPermission,
    );
  }
}

/// Inline error message (for forms, etc.)
class InlineError extends StatelessWidget {
  final String message;
  final bool isVisible;
  final EdgeInsetsGeometry? padding;

  const InlineError({
    super.key,
    required this.message,
    this.isVisible = true,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    if (!isVisible) return const SizedBox.shrink();
    
    return Padding(
      padding: padding ?? const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Icon(
            Icons.error_outline_rounded,
            color: AppColors.danger,
            size: 16,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: AppColors.danger,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 200.ms).shake(duration: 300.ms, hz: 3);
  }
}

/// Error snackbar content
class ErrorSnackBarContent extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const ErrorSnackBarContent({
    super.key,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.error_outline_rounded,
          color: Colors.white,
          size: 20,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            message,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
            ),
          ),
        ),
        if (onRetry != null)
          TextButton(
            onPressed: onRetry,
            child: const Text(
              'RETRY',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
      ],
    );
  }
}
