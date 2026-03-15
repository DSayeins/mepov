import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/themes/app_theme.dart';

// ─────────────────────────────────────────────
//  NOTIFICATION MIXIN
//  Usage :
//    class _MyState extends State<MyWidget>
//        with NotificationMixin<MyWidget> { ... }
//
//    showSuccess('Enregistré');
//    showError('Erreur');
//    showWarning('Attention');
//    showInfo('Info');
// ─────────────────────────────────────────────

mixin NotificationMixin<T extends StatefulWidget> on State<T> {
  OverlayEntry? _overlayEntry;

  void showSuccess(String message, {Duration duration = const Duration(seconds: 3)}) => _showOverlay(
    message: message,
    icon: FontAwesomeIcons.circleCheck,
    iconColor: AppColors.success,
    duration: duration,
  );

  void showError(String message, {Duration duration = const Duration(seconds: 4)}) => _showOverlay(
    message: message,
    icon: FontAwesomeIcons.circleExclamation,
    iconColor: AppColors.danger,
    duration: duration,
  );

  void showInfo(String message, {Duration duration = const Duration(seconds: 3)}) => _showOverlay(
    message: message,
    icon: FontAwesomeIcons.circleInfo,
    iconColor: AppColors.accent,
    duration: duration,
  );

  void showWarning(String message, {Duration duration = const Duration(seconds: 4)}) => _showOverlay(
    message: message,
    icon: FontAwesomeIcons.triangleExclamation,
    iconColor: AppColors.warning,
    duration: duration,
  );

  void closeNotification() => _removeOverlay();

  void _showOverlay({
    required String message,
    required IconData icon,
    required Color iconColor,
    required Duration duration,
  }) {
    if (!mounted) return;

    _removeOverlay();

    final entry = OverlayEntry(
      builder: (_) => _NotificationOverlay(message: message, icon: icon, iconColor: iconColor, onClose: _removeOverlay),
    );

    _overlayEntry = entry;
    Overlay.of(context).insert(entry);

    Future.delayed(duration, () {
      if (_overlayEntry == entry) _removeOverlay();
    });
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }
}

// ─────────────────────────────────────────────
//  NOTIFICATION SERVICE
//  Pour les contextes sans State (ex: BLoC, service)
// ─────────────────────────────────────────────

class NotificationService {
  NotificationService._();

  static OverlayEntry? _overlayEntry;

  static void showSuccess(BuildContext context, String message, {Duration duration = const Duration(seconds: 3)}) =>
      _show(
        context: context,
        message: message,
        icon: FontAwesomeIcons.circleCheck,
        iconColor: AppColors.success,
        duration: duration,
      );

  static void showError(BuildContext context, String message, {Duration duration = const Duration(seconds: 4)}) =>
      _show(
        context: context,
        message: message,
        icon: FontAwesomeIcons.circleExclamation,
        iconColor: AppColors.danger,
        duration: duration,
      );

  static void showInfo(BuildContext context, String message, {Duration duration = const Duration(seconds: 3)}) => _show(
    context: context,
    message: message,
    icon: FontAwesomeIcons.circleInfo,
    iconColor: AppColors.accent,
    duration: duration,
  );

  static void showWarning(BuildContext context, String message, {Duration duration = const Duration(seconds: 4)}) =>
      _show(
        context: context,
        message: message,
        icon: FontAwesomeIcons.triangleExclamation,
        iconColor: AppColors.warning,
        duration: duration,
      );

  static void close() => _removeOverlay();

  static void _show({
    required BuildContext context,
    required String message,
    required IconData icon,
    required Color iconColor,
    required Duration duration,
  }) {
    _removeOverlay();

    final entry = OverlayEntry(
      builder: (_) => _NotificationOverlay(message: message, icon: icon, iconColor: iconColor, onClose: _removeOverlay),
    );

    _overlayEntry = entry;
    Overlay.of(context).insert(entry);

    Future.delayed(duration, () {
      if (_overlayEntry == entry) _removeOverlay();
    });
  }

  static void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }
}

// ─────────────────────────────────────────────
//  NOTIFICATION OVERLAY  (interne)
// ─────────────────────────────────────────────

class _NotificationOverlay extends StatefulWidget {
  const _NotificationOverlay({
    required this.message,
    required this.icon,
    required this.iconColor,
    required this.onClose,
  });

  final String message;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onClose;

  @override
  State<_NotificationOverlay> createState() => _NotificationOverlayState();
}

class _NotificationOverlayState extends State<_NotificationOverlay> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 220))
    ..forward();

  late final Animation<double> _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);

  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, 0.3),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: FadeTransition(
            opacity: _fade,
            child: SlideTransition(
              position: _slide,
              child: Material(
                color: Colors.transparent,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.bgElevated,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: widget.iconColor.withValues(alpha: 0.25)),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.shadow.withValues(alpha: 0.30),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: [
                        Icon(widget.icon, size: 18, color: widget.iconColor),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(child: Text(widget.message, style: AppTextStyles.bodyStrong.copyWith(fontSize: 13))),
                        const SizedBox(width: AppSpacing.sm),
                        GestureDetector(
                          onTap: widget.onClose,
                          child: const Icon(FontAwesomeIcons.xmark, size: 13, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  NOTIFICATION BANNER  (inline dans une page)
// ─────────────────────────────────────────────

enum NotificationType { success, error, warning, info }

class NotificationBanner extends StatelessWidget {
  const NotificationBanner({
    super.key,
    required this.message,
    this.type = NotificationType.info,
    this.onClose,
    this.showIcon = true,
  });

  final String message;
  final NotificationType type;
  final VoidCallback? onClose;
  final bool showIcon;

  static const _icons = <NotificationType, IconData>{
    NotificationType.success: FontAwesomeIcons.circleCheck,
    NotificationType.error: FontAwesomeIcons.circleExclamation,
    NotificationType.warning: FontAwesomeIcons.triangleExclamation,
    NotificationType.info: FontAwesomeIcons.circleInfo,
  };

  static const _colors = <NotificationType, Color>{
    NotificationType.success: AppColors.success,
    NotificationType.error: AppColors.danger,
    NotificationType.warning: AppColors.warning,
    NotificationType.info: AppColors.accent,
  };

  static const _bgs = <NotificationType, Color>{
    NotificationType.success: AppColors.successSoft,
    NotificationType.error: AppColors.dangerSoft,
    NotificationType.warning: AppColors.warningSoft,
    NotificationType.info: AppColors.accentSoft,
  };

  @override
  Widget build(BuildContext context) {
    final color = _colors[type]!;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: _bgs[type],
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: color.withValues(alpha: 0.30)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            if (showIcon) ...[Icon(_icons[type], size: 18, color: color), const SizedBox(width: AppSpacing.md)],
            Expanded(child: Text(message, style: AppTextStyles.bodyStrong.copyWith(fontSize: 13))),
            if (onClose != null) ...[
              const SizedBox(width: AppSpacing.sm),
              GestureDetector(
                onTap: onClose,
                child: Icon(FontAwesomeIcons.xmark, size: 13, color: color),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
