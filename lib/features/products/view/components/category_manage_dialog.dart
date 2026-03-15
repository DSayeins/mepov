import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/models/category.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/features/products/view/bloc/category_bloc.dart';

// ─────────────────────────────────────────────
//  CATEGORY MANAGE DIALOG
//  CRUD complet pour les catégories de produits
// ─────────────────────────────────────────────

class CategoryManageDialog extends StatelessWidget {
  const CategoryManageDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: context.read<CategoryBloc>(),
      child: const _CategoryManageDialogContent(),
    );
  }
}

class _CategoryManageDialogContent extends StatefulWidget {
  const _CategoryManageDialogContent();

  @override
  State<_CategoryManageDialogContent> createState() => _CategoryManageDialogContentState();
}

class _CategoryManageDialogContentState extends State<_CategoryManageDialogContent> {
  final _nameController = TextEditingController();
  int _selectedColorIndex = 0;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.xxl),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 640),
        decoration: BoxDecoration(
          color: AppColors.bgSurface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(context),
            const Divider(height: 1, color: AppColors.border),
            Flexible(
              child: BlocBuilder<CategoryBloc, CategoryState>(
                builder: (context, state) {
                  final categories = state is CategoryLoaded ? state.categories : <Category>[];
                  final isLoading = state is CategoryLoading;

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildAddForm(context, isLoading),
                      const Divider(height: 1, color: AppColors.border),
                      Flexible(
                        child: isLoading
                            ? const Padding(
                                padding: EdgeInsets.all(AppSpacing.xl),
                                child: Center(
                                  child: SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  ),
                                ),
                              )
                            : categories.isEmpty
                            ? Padding(
                                padding: const EdgeInsets.all(AppSpacing.xl),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(FontAwesomeIcons.tag, size: 28, color: AppColors.textMuted),
                                    const SizedBox(height: AppSpacing.md),
                                    Text(
                                      'Aucune catégorie',
                                      style: AppTextStyles.body.copyWith(color: AppColors.textMuted),
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(
                                      'Créez votre première catégorie ci-dessus',
                                      style: AppTextStyles.bodySmall,
                                    ),
                                  ],
                                ),
                              )
                            : ListView.separated(
                                shrinkWrap: true,
                                padding: const EdgeInsets.all(AppSpacing.md),
                                itemCount: categories.length,
                                separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
                                itemBuilder: (context, index) => _CategoryListItem(
                                  category: categories[index],
                                  onDelete: () => _confirmDelete(context, categories[index]),
                                ),
                              ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.lg),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF9B59B6), Color(0xFF6C3483)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppRadius.xl),
          topRight: Radius.circular(AppRadius.xl),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0x33FFFFFF),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: const Icon(FontAwesomeIcons.tag, color: Colors.white, size: 18),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Catégories',
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Gérer les catégories de produits',
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(FontAwesomeIcons.xmark, color: Colors.white, size: 16),
            style: IconButton.styleFrom(
              backgroundColor: const Color(0x33FFFFFF),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddForm(BuildContext context, bool isLoading) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Nouvelle catégorie', style: AppTextStyles.label),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: _buildNameField(),
              ),
              const SizedBox(width: AppSpacing.sm),
              _buildSubmitButton(context, isLoading),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          _buildColorPicker(),
        ],
      ),
    );
  }

  Widget _buildNameField() {
    return Container(
      height: 42,
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: TextField(
        controller: _nameController,
        textCapitalization: TextCapitalization.words,
        style: AppTextStyles.body,
        decoration: const InputDecoration(
          hintText: 'Nom de la catégorie...',
          hintStyle: TextStyle(
            fontFamily: 'Sora',
            fontSize: 13,
            color: AppColors.textMuted,
          ),
          border: InputBorder.none,
          isCollapsed: true,
        ),
        onSubmitted: (_) => _submitCreate(context),
      ),
    );
  }

  Widget _buildSubmitButton(BuildContext context, bool isLoading) {
    return SizedBox(
      height: 42,
      child: FilledButton.icon(
        onPressed: isLoading ? null : () => _submitCreate(context),
        style: FilledButton.styleFrom(
          backgroundColor: Category.palette[_selectedColorIndex],
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        ),
        icon: isLoading
            ? const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : const Icon(FontAwesomeIcons.plus, size: 12),
        label: const Text(
          'Ajouter',
          style: TextStyle(fontFamily: 'Sora', fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildColorPicker() {
    return Wrap(
      spacing: AppSpacing.xs,
      children: List.generate(Category.palette.length, (i) {
        final color = Category.palette[i];
        final isSelected = _selectedColorIndex == i;
        return GestureDetector(
          onTap: () => setState(() => _selectedColorIndex = i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? Colors.white : Colors.transparent,
                width: 2,
              ),
              boxShadow: isSelected
                  ? [BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 6, spreadRadius: 1)]
                  : null,
            ),
            child: isSelected
                ? const Icon(Icons.check, size: 14, color: Colors.white)
                : null,
          ),
        );
      }),
    );
  }

  void _submitCreate(BuildContext context) {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    context.read<CategoryBloc>().add(CategoryCreate(name: name, colorIndex: _selectedColorIndex));
    _nameController.clear();
    setState(() => _selectedColorIndex = 0);
  }

  void _confirmDelete(BuildContext context, Category category) {
    showDialog<void>(
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<CategoryBloc>(),
        child: _DeleteConfirmDialog(category: category),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  CATEGORY LIST ITEM
// ─────────────────────────────────────────────

class _CategoryListItem extends StatefulWidget {
  const _CategoryListItem({required this.category, required this.onDelete});

  final Category category;
  final VoidCallback onDelete;

  @override
  State<_CategoryListItem> createState() => _CategoryListItemState();
}

class _CategoryListItemState extends State<_CategoryListItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.category.color;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        decoration: BoxDecoration(
          color: _hovered ? AppColors.bgHover : AppColors.bgElevated,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          child: Row(
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(widget.category.name, style: AppTextStyles.body),
              ),
              IconButton(
                onPressed: widget.onDelete,
                icon: const Icon(FontAwesomeIcons.trash, size: 13),
                color: AppColors.danger,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.dangerSoft,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
                  minimumSize: const Size(32, 32),
                  padding: EdgeInsets.zero,
                ),
                tooltip: 'Supprimer',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  DELETE CONFIRM DIALOG
// ─────────────────────────────────────────────

class _DeleteConfirmDialog extends StatelessWidget {
  const _DeleteConfirmDialog({required this.category});

  final Category category;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: const BorderSide(color: AppColors.border),
      ),
      title: Row(
        children: [
          const Icon(FontAwesomeIcons.triangleExclamation, color: AppColors.danger, size: 16),
          const SizedBox(width: AppSpacing.sm),
          Text('Supprimer la catégorie', style: AppTextStyles.bodyStrong),
        ],
      ),
      content: RichText(
        text: TextSpan(
          style: AppTextStyles.body,
          children: [
            const TextSpan(text: 'Supprimer '),
            TextSpan(
              text: '"${category.name}"',
              style: AppTextStyles.bodyStrong,
            ),
            const TextSpan(text: ' ? Les produits associés seront marqués sans catégorie.'),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Annuler', style: AppTextStyles.body.copyWith(color: AppColors.textSecondary)),
        ),
        FilledButton(
          onPressed: () {
            context.read<CategoryBloc>().add(CategoryDelete(category.id));
            Navigator.pop(context);
          },
          style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
          child: const Text('Supprimer'),
        ),
      ],
    );
  }
}
