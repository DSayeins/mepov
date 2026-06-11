import 'package:flutter/material.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';

/// Affiche une boîte de confirmation et appelle [onConfirm] si l'utilisateur valide.
///
/// Usage :
/// ```dart
/// showConfirmDialog(
///   context: context,
///   title: AppTexts.delete,
///   message: AppTexts.productDeleteConfirm,
///   isDanger: true,
///   onConfirm: () => bloc.add(DeleteProductRequested(id)),
/// );
/// ```
void showConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  required VoidCallback onConfirm,
  String? confirmLabel,
  bool isDanger = false,
}) {
  showDialog(
    context: context,
    builder: (dialogCtx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      title: Text(title, style: AppTextStyles.h2),
      content: Text(message, style: AppTextStyles.body),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogCtx).pop(),
          child: const Text(AppTexts.cancel),
        ),
        FilledButton(
          style: isDanger
              ? FilledButton.styleFrom(backgroundColor: AppColors.danger)
              : null,
          onPressed: () {
            Navigator.of(dialogCtx).pop();
            onConfirm();
          },
          child: Text(confirmLabel ?? AppTexts.confirm),
        ),
      ],
    ),
  );
}
