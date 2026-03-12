import 'package:flutter/material.dart';

class AnimatedErrorWidget extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onRetry;
  final IconData? icon;

  const AnimatedErrorWidget({
    super.key,
    this.title = 'Error',
    required this.message,
    this.onRetry,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red[200]!),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Animated error icon
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 600),
            builder: (context, value, child) {
              return Transform.scale(
                scale: 0.5 + (value * 0.5),
                child: Opacity(
                  opacity: value,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.red[100],
                    ),
                    child: Icon(
                      icon ?? Icons.error_outline,
                      size: 40,
                      color: Colors.red[600],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: Colors.red[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.red[700],
            ),
            textAlign: TextAlign.center,
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[600],
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class AnimatedSuccessWidget extends StatefulWidget {
  final String title;
  final String message;
  final VoidCallback? onDismiss;
  final Duration displayDuration;

  const AnimatedSuccessWidget({
    super.key,
    this.title = 'Success',
    required this.message,
    this.onDismiss,
    this.displayDuration = const Duration(seconds: 3),
  });

  @override
  State<AnimatedSuccessWidget> createState() => _AnimatedSuccessWidgetState();
}

class _AnimatedSuccessWidgetState extends State<AnimatedSuccessWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _controller.forward();

    // Auto dismiss
    Future.delayed(widget.displayDuration, () {
      if (mounted) {
        _controller.reverse().then((_) {
          if (mounted) {
            widget.onDismiss?.call();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ScaleTransition(
      scale: Tween<double>(begin: 0.5, end: 1.0).animate(
        CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.green[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.green[200]!),
          boxShadow: [
            BoxShadow(
              color: Colors.green[200]!.withValues(alpha: 0.5),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Animated checkmark
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 800),
              builder: (context, value, child) {
                return CustomPaint(
                  size: const Size(80, 80),
                  painter: CheckmarkPainter(value),
                );
              },
            ),
            const SizedBox(height: 16),
            Text(
              widget.title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: Colors.green[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.green[700],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class CheckmarkPainter extends CustomPainter {
  final double animationProgress;

  CheckmarkPainter(this.animationProgress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.green[600]!
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final radius = size.width / 3;

    // Draw circle
    canvas.drawCircle(Offset(centerX, centerY), radius, paint);

    // Draw checkmark
    const checkmarkStart = 0.3;
    const checkmarkEnd = 1.0;

    if (animationProgress >= checkmarkStart) {
      final checkProgress =
          (animationProgress - checkmarkStart) / (checkmarkEnd - checkmarkStart);

      final path = Path();
      path.moveTo(centerX - radius * 0.3, centerY + radius * 0.1);
      path.lineTo(
        centerX - radius * 0.3 +
            (centerX - radius * 0.05 - (centerX - radius * 0.3)) * checkProgress,
        centerY + radius * 0.1 +
            ((centerY + radius * 0.4) - (centerY + radius * 0.1)) * checkProgress,
      );

      canvas.drawPath(path, paint);

      if (checkProgress >= 0.5) {
        final secondLineProgress = (checkProgress - 0.5) / 0.5;
        final path2 = Path();
        path2.moveTo(centerX - radius * 0.05, centerY + radius * 0.4);
        path2.lineTo(
          centerX - radius * 0.05 +
              (radius * 0.5) * secondLineProgress,
          centerY + radius * 0.4 -
              (radius * 0.5) * secondLineProgress,
        );
        canvas.drawPath(path2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(CheckmarkPainter oldDelegate) {
    return oldDelegate.animationProgress != animationProgress;
  }
}

class AnimatedLoadingWidget extends StatelessWidget {
  final String message;
  final Color? color;

  const AnimatedLoadingWidget({
    super.key,
    this.message = 'Loading...',
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayColor = color ?? theme.colorScheme.primary;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Animated loading circle
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 1500),
            onEnd: () {},
            builder: (context, value, child) {
              return Transform.rotate(
                angle: value * 6.28,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: displayColor.withValues(alpha: 0.2),
                      width: 4,
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border(
                        top: BorderSide(
                          color: displayColor,
                          width: 4,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          Text(
            message,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: const Color(0xFF6B7280),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class AnimatedNotificationWidget extends StatefulWidget {
  final String message;
  final NotificationType type;
  final Duration displayDuration;
  final VoidCallback? onDismiss;

  const AnimatedNotificationWidget({
    super.key,
    required this.message,
    this.type = NotificationType.info,
    this.displayDuration = const Duration(seconds: 4),
    this.onDismiss,
  });

  @override
  State<AnimatedNotificationWidget> createState() =>
      _AnimatedNotificationWidgetState();
}

enum NotificationType { success, error, warning, info }

class _AnimatedNotificationWidgetState extends State<AnimatedNotificationWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _controller.forward();

    Future.delayed(widget.displayDuration, () {
      if (mounted) {
        _controller.reverse().then((_) {
          if (mounted) {
            widget.onDismiss?.call();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = _getColors();

    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(0, -1), end: Offset.zero)
          .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut)),
      child: Container(
        decoration: BoxDecoration(
          color: colors['bg'],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: colors['border']!),
          boxShadow: [
            BoxShadow(
              color: colors['shadow']!.withValues(alpha: 0.2),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(colors['icon'] as IconData, color: colors['color']),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                widget.message,
                style: TextStyle(
                  color: colors['color'],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            GestureDetector(
              onTap: () {
                _controller.reverse().then((_) {
                  widget.onDismiss?.call();
                });
              },
              child: Icon(Icons.close, color: colors['color'], size: 20),
            ),
          ],
        ),
      ),
    );
  }

  Map<String, dynamic> _getColors() {
    switch (widget.type) {
      case NotificationType.success:
        return {
          'bg': Colors.green[50],
          'border': Colors.green[200],
          'color': Colors.green[600],
          'shadow': Colors.green[200],
          'icon': Icons.check_circle_outline,
        };
      case NotificationType.error:
        return {
          'bg': Colors.red[50],
          'border': Colors.red[200],
          'color': Colors.red[600],
          'shadow': Colors.red[200],
          'icon': Icons.error_outline,
        };
      case NotificationType.warning:
        return {
          'bg': Colors.orange[50],
          'border': Colors.orange[200],
          'color': Colors.orange[600],
          'shadow': Colors.orange[200],
          'icon': Icons.warning_outlined,
        };
      case NotificationType.info:
        return {
          'bg': Colors.blue[50],
          'border': Colors.blue[200],
          'color': Colors.blue[600],
          'shadow': Colors.blue[200],
          'icon': Icons.info_outlined,
        };
    }
  }
}
