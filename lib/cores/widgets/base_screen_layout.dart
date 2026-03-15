import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/themes/app_theme.dart';

// ─────────────────────────────────────────────
//  BASE SCREEN LAYOUT
// ─────────────────────────────────────────────

class BaseScreenLayout extends StatelessWidget {
  const BaseScreenLayout({super.key, this.header, this.body, this.floatingActionButton});

  final Widget? header;
  final Widget? body;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      // Container → ColoredBox (pas de boxing inutile)
      color: AppColors.bgBase,
      child: Column(
        children: [
          if (header != null) ...[header!, const SizedBox(height: AppSpacing.md)],
          if (body != null) Expanded(child: body!),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  SCREEN HEADER
// ─────────────────────────────────────────────

class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.actions,
    this.breadcrumbs,
    this.backgroundColor,
    this.padding,
  });

  final String title;
  final Widget? subtitle;
  final IconData? icon;
  final List<Widget>? actions;

  /// Breadcrumbs optionnels affichés au-dessus du titre.
  /// Usage :
  ///   breadcrumbs: [
  ///     AppBreadcrumb(label: 'Accueil', onTap: () => ...),
  ///     AppBreadcrumb(label: 'Produits'),
  ///   ]
  final List<AppBreadcrumb>? breadcrumbs;

  final Color? backgroundColor;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.bgSurface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Breadcrumbs (facultatif) ───────
            if (breadcrumbs != null && breadcrumbs!.isNotEmpty) ...[
              _BreadcrumbBar(items: breadcrumbs!),
              const SizedBox(height: AppSpacing.sm),
            ],

            // ── Titre + actions ────────────────
            Row(
              children: [
                if (icon != null) ...[_IconBox(icon: icon!), const SizedBox(width: AppSpacing.md)],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, style: AppTextStyles.h2),
                      if (subtitle != null) ...[const SizedBox(height: 2), subtitle!],
                    ],
                  ),
                ),
                if (actions != null && actions!.isNotEmpty) ...[const SizedBox(width: AppSpacing.md), ...actions!],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  BREADCRUMB MODEL
// ─────────────────────────────────────────────

class AppBreadcrumb {
  const AppBreadcrumb({required this.label, this.icon, this.onTap});

  final String label;
  final IconData? icon;

  /// Si null → item courant (non cliquable, style actif).
  final VoidCallback? onTap;

  bool get isCurrent => onTap == null;
}

// ─────────────────────────────────────────────
//  BREADCRUMB BAR
// ─────────────────────────────────────────────

class _BreadcrumbBar extends StatelessWidget {
  const _BreadcrumbBar({required this.items});
  final List<AppBreadcrumb> items;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < items.length; i++) ...[
          _BreadcrumbItem(item: items[i]),
          if (i < items.length - 1) const _BreadcrumbSeparator(),
        ],
      ],
    );
  }
}

class _BreadcrumbItem extends StatelessWidget {
  const _BreadcrumbItem({required this.item});
  final AppBreadcrumb item;

  @override
  Widget build(BuildContext context) {
    final isCurrent = item.isCurrent;
    final color = isCurrent ? AppColors.textPrimary : AppColors.textMuted;

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (item.icon != null) ...[Icon(item.icon, size: 10, color: color), const SizedBox(width: 4)],
        Text(
          item.label,
          style: AppTextStyles.label.copyWith(fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w400, color: color),
        ),
      ],
    );

    if (isCurrent) return content;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(onTap: item.onTap, child: content),
    );
  }
}

class _BreadcrumbSeparator extends StatelessWidget {
  const _BreadcrumbSeparator();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 6),
      child: Icon(FontAwesomeIcons.chevronRight, size: 8, color: AppColors.textMuted),
    );
  }
}

class _IconBox extends StatelessWidget {
  const _IconBox({required this.icon});
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: SizedBox(width: 40, height: 40, child: Icon(icon, size: 18, color: AppColors.accent)),
    );
  }
}

// ─────────────────────────────────────────────
//  SEARCH BAR
// ─────────────────────────────────────────────

class AppSearchBar extends StatefulWidget {
  const AppSearchBar({
    super.key,
    required this.onChanged,
    this.onClear,
    this.controller,
    this.hint,
    this.autofocus = false,
  });

  final ValueChanged<String> onChanged;
  final VoidCallback? onClear;
  final TextEditingController? controller;
  final String? hint;
  final bool autofocus;

  @override
  State<AppSearchBar> createState() => _AppSearchBarState();
}

class _AppSearchBarState extends State<AppSearchBar> {
  bool _isFocused = false;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    // Écoute les changements du controller pour reconstruire le bouton clear
    widget.controller?.addListener(_onControllerChange);
  }

  @override
  void didUpdateWidget(AppSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_onControllerChange);
      widget.controller?.addListener(_onControllerChange);
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onControllerChange);
    super.dispose();
  }

  void _onControllerChange() {
    final hasText = widget.controller!.text.isNotEmpty;
    if (hasText != _hasText) setState(() => _hasText = hasText);
  }

  void _clear() {
    widget.controller?.clear();
    widget.onChanged('');
    widget.onClear?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: (hasFocus) => setState(() => _isFocused = hasFocus),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.bgElevated,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: _isFocused ? AppColors.accent : AppColors.border, width: _isFocused ? 2 : 1),
        ),
        child: Row(
          children: [
            Icon(
              FontAwesomeIcons.magnifyingGlass,
              size: 16,
              color: _isFocused ? AppColors.accent : AppColors.textMuted,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: TextField(
                controller: widget.controller,
                autofocus: widget.autofocus,
                style: AppTextStyles.bodyStrong.copyWith(fontSize: 14),
                decoration: InputDecoration(
                  hintText: widget.hint ?? 'Rechercher...',
                  hintStyle: AppTextStyles.placeholder,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  isCollapsed: true,
                ),
                onChanged: widget.onChanged,
              ),
            ),
            if (_hasText) ...[
              const SizedBox(width: AppSpacing.sm),
              GestureDetector(
                onTap: _clear,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.textMuted.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(FontAwesomeIcons.xmark, size: 12, color: AppColors.textMuted),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  CONTENT STATES
// ─────────────────────────────────────────────

class LoadingContent extends StatelessWidget {
  const LoadingContent({super.key, this.message, this.color});

  final String? message;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.accent;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(c)),
          if (message != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(message!, style: AppTextStyles.body.copyWith(color: c)),
          ],
        ],
      ),
    );
  }
}

class EmptyContent extends StatelessWidget {
  const EmptyContent({super.key, required this.icon, required this.title, this.subtitle, this.action});

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: AppColors.textMuted.withValues(alpha: 0.5)), // couleur magic → thème
          const SizedBox(height: AppSpacing.lg),
          Text(title, style: AppTextStyles.h3.copyWith(fontSize: 18)),
          if (subtitle != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(subtitle!, textAlign: TextAlign.center, style: AppTextStyles.body),
          ],
          if (action != null) ...[const SizedBox(height: AppSpacing.lg), action!],
        ],
      ),
    );
  }
}

class ErrorContent extends StatelessWidget {
  const ErrorContent({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(FontAwesomeIcons.triangleExclamation, size: 64, color: AppColors.danger),
          const SizedBox(height: AppSpacing.lg),
          Text(message, textAlign: TextAlign.center, style: AppTextStyles.h3),
          if (onRetry != null) ...[
            const SizedBox(height: AppSpacing.lg),
            ActionButton(
              label: 'Réessayer',
              icon: FontAwesomeIcons.rotateRight,
              size: ActionButtonSize.small,
              onPressed: onRetry!,
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  CONTENT SWITCHER
// ─────────────────────────────────────────────

class ContentSwitcher<T> extends StatelessWidget {
  const ContentSwitcher({
    super.key,
    required this.data,
    required this.onBuildSuccess,
    this.isLoading = false,
    this.error,
    this.emptyMessage,
    this.emptyIcon, // Ajout : icône personnalisable
    this.emptySubtitle, // Ajout : sous-titre personnalisable
    this.emptyAction, // Ajout : action sur l'état vide
    this.loadingMessage,
    this.onRetry,
  });

  final List<T> data;
  final Widget Function(List<T> data) onBuildSuccess;
  final bool isLoading;
  final String? error;
  final String? emptyMessage;
  final IconData? emptyIcon;
  final String? emptySubtitle;
  final Widget? emptyAction;
  final String? loadingMessage;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (isLoading) return LoadingContent(message: loadingMessage);
    if (error != null) return ErrorContent(message: error!, onRetry: onRetry);
    if (data.isEmpty) {
      return EmptyContent(
        icon: emptyIcon ?? FontAwesomeIcons.boxOpen,
        title: emptyMessage ?? 'Aucune donnée',
        subtitle: emptySubtitle,
        action: emptyAction,
      );
    }
    return onBuildSuccess(data);
  }
}

// ─────────────────────────────────────────────
//  ACTION BUTTON
// ─────────────────────────────────────────────

enum ActionButtonVariant { primary, success, danger, outlined, warning }

enum ActionButtonSize { small, medium, large }

class ActionButton extends StatelessWidget {
  const ActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.variant = ActionButtonVariant.primary,
    this.isLoading = false,
    this.size = ActionButtonSize.medium,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final ActionButtonVariant variant;
  final bool isLoading;
  final ActionButtonSize size;

  // ── Constantes ──────────────────────────────
  static const _heights = {ActionButtonSize.small: 36.0, ActionButtonSize.medium: 44.0, ActionButtonSize.large: 52.0};
  static const _iconSizes = {ActionButtonSize.small: 12.0, ActionButtonSize.medium: 14.0, ActionButtonSize.large: 16.0};
  static const _fontSizes = {ActionButtonSize.small: 12.0, ActionButtonSize.medium: 14.0, ActionButtonSize.large: 16.0};

  @override
  Widget build(BuildContext context) {
    final height = _heights[size]!;
    final iconSize = _iconSizes[size]!;
    final fontSize = _fontSizes[size]!;
    final isOutlined = variant == ActionButtonVariant.outlined;

    final bgColor = switch (variant) {
      ActionButtonVariant.primary => AppColors.accent,
      ActionButtonVariant.success => AppColors.success,
      ActionButtonVariant.danger => AppColors.danger,
      ActionButtonVariant.outlined => Colors.transparent,
      ActionButtonVariant.warning => AppColors.warning,
    };

    final fgColor = isOutlined ? AppColors.textPrimary : Colors.white;

    final iconWidget = isLoading
        ? SizedBox(
            width: iconSize + 4,
            height: iconSize + 4,
            child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(fgColor)),
          )
        : Icon(icon, size: iconSize);

    final labelWidget = Text(label, style: AppTextStyles.button(fontSize: fontSize));

    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md));

    if (isOutlined) {
      // OutlinedButton pour la variante outlined — bordure visible
      return SizedBox(
        height: height,
        child: OutlinedButton.icon(
          onPressed: isLoading ? null : onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: fgColor,
            side: BorderSide(color: AppColors.border),
            shape: shape,
          ),
          icon: iconWidget,
          label: labelWidget,
        ),
      );
    }

    return SizedBox(
      height: height,
      child: FilledButton.icon(
        onPressed: isLoading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: fgColor,
          disabledBackgroundColor: AppColors.textMuted,
          shape: shape,
        ),
        icon: iconWidget,
        label: labelWidget,
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  INFO CARD
// ─────────────────────────────────────────────

class InfoCard extends StatelessWidget {
  const InfoCard({
    super.key,
    required this.title,
    required this.value,
    this.icon,
    this.subtitle,
    this.color,
    this.onTap,
  });

  final String title;
  final String value;
  final IconData? icon;
  final String? subtitle;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color ?? AppColors.bgSurface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 16, color: AppColors.textMuted),
                    const SizedBox(width: AppSpacing.xs),
                  ],
                  Text(title, style: AppTextStyles.label),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(value, style: AppTextStyles.h3),
              if (subtitle != null) ...[const SizedBox(height: 2), Text(subtitle!, style: AppTextStyles.bodySmall)],
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  STATS CARD
// ─────────────────────────────────────────────

class StatsCard extends StatelessWidget {
  const StatsCard({
    super.key,
    required this.title,
    required this.value,
    this.icon,
    this.isPositive = true,
    this.trendValue,
    this.color,
  });

  final String title;
  final String value;
  final IconData? icon;
  final bool isPositive;
  final String? trendValue;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final accentColor = color ?? AppColors.accent;
    final trendColor = isPositive ? AppColors.success : AppColors.danger;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (icon != null)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: SizedBox(width: 40, height: 40, child: Icon(icon, size: 18, color: accentColor)),
                  ),
                const Spacer(),
                if (trendValue != null) _TrendBadge(value: trendValue!, isPositive: isPositive, color: trendColor),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(value, style: AppTextStyles.amountLarge),
            const SizedBox(height: 2),
            Text(title, style: AppTextStyles.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _TrendBadge extends StatelessWidget {
  const _TrendBadge({required this.value, required this.isPositive, required this.color});
  final String value;
  final bool isPositive;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(6)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(isPositive ? FontAwesomeIcons.arrowTrendUp : FontAwesomeIcons.arrowTrendDown, size: 10, color: color),
            const SizedBox(width: 4),
            Text(value, style: AppTextStyles.badge.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}
