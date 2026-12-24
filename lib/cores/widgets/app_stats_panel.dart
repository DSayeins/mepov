import 'package:flutter/material.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';

class AppStatsPanel<T> extends StatelessWidget {
  const AppStatsPanel({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.items,
    required this.itemBuilder,
    this.loading = false,
    this.subtitle,
    this.emptyMessage,
  });

  final String title;
  final IconData icon;
  final Color color;
  final List<T> items;
  final Widget Function(T item) itemBuilder;
  final bool loading;

  /// Précision sous le titre (ex. : critère de sélection des éléments).
  final String? subtitle;

  /// Message affiché à la place de la liste quand [items] est vide ; sans lui, la liste reste vide.
  final String? emptyMessage;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
            child: Row(
              children: [
                Icon(icon, size: 16, color: color),
                const SizedBox(width: AppSpacing.xs),
                Text(title, style: AppTextStyles.bodyMedium),
                const Spacer(),
                Text('${items.length}', style: AppTextStyles.bodySm.copyWith(color: AppColors.textMuted)),
              ],
            ),
          ),
          if (subtitle != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
              child: Text(subtitle!, style: AppTextStyles.caption),
            ),
          const Divider(height: 1),
          if (loading)
            const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Center(child: CircularProgressIndicator(semanticsLabel: AppTexts.loading)),
            )
          else if (items.isEmpty && emptyMessage != null)
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text(emptyMessage!, style: AppTextStyles.bodySm, textAlign: TextAlign.center),
                ),
              ),
            )
          else
            Expanded(
              child: ListView.separated(
                itemCount: items.length,
                separatorBuilder: (_, _) => const Divider(height: 1, color: AppColors.divider),
                itemBuilder: (_, i) => itemBuilder(items[i]),
              ),
            ),
        ],
      ),
    );
  }
}
