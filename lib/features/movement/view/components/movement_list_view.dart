import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/movement.dart';
import 'package:mepov/cores/models/user.dart';

// ─────────────────────────────────────────────
//  MOVEMENT LIST VIEW
//  Liste des mouvements de stock
// ─────────────────────────────────────────────

class MovementListView extends StatelessWidget {
  const MovementListView({
    super.key,
    required this.movements,
    this.user,
    this.onDelete,
  });

  final List<Movement> movements;
  final User? user;
  final Function(Movement)? onDelete;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: movements.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) {
        return _MovementListItem(
          movement: movements[index],
          index: index,
          canDelete: user?.role == 'admin' && onDelete != null,
          onDelete: onDelete != null ? () => onDelete!(movements[index]) : () {},
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
//  MOVEMENT LIST ITEM
// ─────────────────────────────────────────────

class _MovementListItem extends StatelessWidget {
  const _MovementListItem({
    required this.movement,
    required this.index,
    required this.canDelete,
    required this.onDelete,
  });

  final Movement movement;
  final int index;
  final bool canDelete;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isSortie = movement.type == 'sortie';
    final typeColor = isSortie ? AppColors.danger : AppColors.success;
    final typeIcon = isSortie ? FontAwesomeIcons.arrowRightFromBracket : FontAwesomeIcons.arrowRightToBracket;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildTypeBadge(typeIcon, typeColor),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: _buildInfo()),
              const SizedBox(width: AppSpacing.md),
              _buildQuantity(typeColor),
              if (canDelete) ...[
                const SizedBox(width: AppSpacing.lg),
                _buildDeleteButton(),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          _buildLocations(),
        ],
      ),
    );
  }

  Widget _buildTypeBadge(IconData icon, Color color) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: 18,
        color: color,
      ),
    );
  }

  Widget _buildInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          movement.type.toUpperCase(),
          style: const TextStyle(
            fontFamily: 'Sora',
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          movement.description,
          style: const TextStyle(
            fontFamily: 'Sora',
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildQuantity(Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Text(
        Convert.intToCurrency(movement.quantity),
        style: TextStyle(
          fontFamily: 'Sora',
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Widget _buildLocations() {
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Icon(FontAwesomeIcons.locationDot, size: 10, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  'De: ${movement.origin}',
                  style: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Row(
            children: [
              Icon(FontAwesomeIcons.locationArrow, size: 10, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  'À: ${movement.destination}',
                  style: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Row(
          children: [
            Icon(FontAwesomeIcons.calendar, size: 10, color: AppColors.textMuted),
            const SizedBox(width: 4),
            Text(
              _formatDate(movement.date),
              style: const TextStyle(
                fontFamily: 'Sora',
                fontSize: 11,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDeleteButton() {
    return IconButton(
      onPressed: onDelete,
      icon: const Icon(FontAwesomeIcons.trash, size: 14),
      color: AppColors.danger,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.danger.withOpacity(0.15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
      ),
      tooltip: 'Supprimer',
    );
  }

  String _formatDate(DateTime date) {
    const months = ['Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Juin', 'Juil', 'Aoû', 'Sep', 'Oct', 'Nov', 'Déc'];
    return '${date.day} ${months[date.month - 1]}';
  }
}
