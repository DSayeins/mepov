import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/models/customer.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/delete_confirmation_dialog.dart';
import 'package:mepov/features/customer/view/bloc/customer_bloc.dart';
import 'package:mepov/features/customer/view/components/customer_edit_form.dart';

// ─────────────────────────────────────────────
//  CUSTOMER LIST VIEW — Card Grid
// ─────────────────────────────────────────────

const _kBannerHeight = 72.0;
const _kAvatarRadius = 30.0; // diameter = 60

const _kAvatarColors = [
  Color(0xFF4F8EF7), // blue
  Color(0xFF34C984), // green
  Color(0xFFF7A94F), // amber
  Color(0xFF8B5CF6), // purple
  Color(0xFF06B6D4), // cyan
  Color(0xFFEC4899), // pink
  Color(0xFF10B981), // emerald
  Color(0xFFF75F5F), // red
];

Color _avatarColor(String name) {
  final hash = name.codeUnits.fold(0, (a, b) => a + b);
  return _kAvatarColors[hash % _kAvatarColors.length];
}

String _initials(Customer c) {
  final parts = c.fullname.trim().split(' ');
  if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  return c.fullname.substring(0, 1).toUpperCase();
}

class CustomerListView extends StatelessWidget {
  const CustomerListView({super.key, required this.customers, this.isGrid = true});

  final List<Customer> customers;
  final bool isGrid;

  @override
  Widget build(BuildContext context) {
    return isGrid ? _buildGrid() : _buildList();
  }

  Widget _buildGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth > 1000 ? 4 : 3;
        return GridView.builder(
          padding: const EdgeInsets.all(AppSpacing.lg),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            childAspectRatio: 0.85,
            crossAxisSpacing: AppSpacing.md,
            mainAxisSpacing: AppSpacing.md,
          ),
          itemCount: customers.length,
          itemBuilder: (_, i) => _CustomerCard(customer: customers[i]),
        );
      },
    );
  }

  Widget _buildList() {
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: customers.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (_, i) => _CustomerRow(customer: customers[i], index: i),
    );
  }
}

// ─────────────────────────────────────────────
//  CUSTOMER CARD
// ─────────────────────────────────────────────

class _CustomerCard extends StatefulWidget {
  const _CustomerCard({required this.customer});
  final Customer customer;

  @override
  State<_CustomerCard> createState() => _CustomerCardState();
}

class _CustomerCardState extends State<_CustomerCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final color = _avatarColor(widget.customer.fullname);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.basic,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: AppColors.bgSurface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: _hovered
                ? color.withValues(alpha: 0.4)
                : AppColors.border,
            width: _hovered ? 1.5 : 1,
          ),
          boxShadow: _hovered
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.12),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ]
              : [
                  BoxShadow(
                    color: AppColors.shadowOverlay(0.15),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: Column(
            children: [
              // ── Bannière + Avatar ──
              _buildBannerWithAvatar(color),

              // ── Contenu ──
              Expanded(child: _buildContent(color)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBannerWithAvatar(Color color) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        // Bannière colorée
        SizedBox(
          height: _kBannerHeight,
          width: double.infinity,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  color.withValues(alpha: 0.18),
                  color.withValues(alpha: 0.08),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: CustomPaint(painter: _DotPatternPainter(color)),
          ),
        ),

        // Avatar qui déborde sur le contenu
        Positioned(
          bottom: -_kAvatarRadius,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: _hovered ? 0.25 : 0.15),
              border: Border.all(
                color: AppColors.bgSurface,
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.3),
                  blurRadius: _hovered ? 16 : 8,
                ),
              ],
            ),
            width: _kAvatarRadius * 2,
            height: _kAvatarRadius * 2,
            child: Center(
              child: Text(
                _initials(widget.customer),
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: color,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContent(Color color) {
    return Padding(
      // top: espace pour avatar qui déborde
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg, _kAvatarRadius + AppSpacing.sm, AppSpacing.lg, 0),
      child: Column(
        children: [
          // ── Nom ──
          Text(
            widget.customer.fullname,
            style: const TextStyle(
              fontFamily: 'Sora',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              letterSpacing: -0.3,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),

          // ── Ville ──
          _InfoRow(
            icon: FontAwesomeIcons.locationDot,
            text: widget.customer.city,
            color: color,
          ),
          const SizedBox(height: AppSpacing.xs),

          // ── Téléphone ──
          _InfoRow(
            icon: FontAwesomeIcons.phone,
            text: widget.customer.phone,
            color: AppColors.textSecondary,
          ),

          const Spacer(),

          // ── Séparateur ──
          const Divider(height: 1, color: AppColors.border),

          // ── Actions ──
          _buildActions(color),
        ],
      ),
    );
  }

  Widget _buildActions(Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _CardAction(
            icon: FontAwesomeIcons.pen,
            label: 'Modifier',
            color: AppColors.accent,
            onPressed: () => showDialog(
              context: context,
              builder: (_) => CustomerEditForm(customer: widget.customer),
            ),
          ),
          SizedBox(
            height: 20,
            child: VerticalDivider(
              width: 1,
              thickness: 1,
              color: AppColors.border,
            ),
          ),
          _CardAction(
            icon: FontAwesomeIcons.trashCan,
            label: 'Supprimer',
            color: AppColors.danger,
            onPressed: () async {
              final confirmed = await showDeleteConfirmation(
                context: context,
                title: 'Supprimer le client',
                message:
                    'Voulez-vous supprimer la fiche de ${widget.customer.fullname} ?',
              );
              if (confirmed && mounted) {
                context
                    .read<CustomerBloc>()
                    .add(CustomerDelete(widget.customer.id));
              }
            },
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  INFO ROW
// ─────────────────────────────────────────────

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 10, color: color.withValues(alpha: 0.7)),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text(
            text,
            style: TextStyle(
              fontFamily: 'Sora',
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  CARD ACTION BUTTON
// ─────────────────────────────────────────────

class _CardAction extends StatefulWidget {
  const _CardAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onPressed;

  @override
  State<_CardAction> createState() => _CardActionState();
}

class _CardActionState extends State<_CardAction> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md, vertical: AppSpacing.xs),
          decoration: BoxDecoration(
            color: _hovered
                ? widget.color.withValues(alpha: 0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon,
                  size: 11,
                  color: widget.color.withValues(alpha: _hovered ? 1.0 : 0.6)),
              const SizedBox(width: AppSpacing.xs),
              Text(
                widget.label,
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color:
                      widget.color.withValues(alpha: _hovered ? 1.0 : 0.6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  CUSTOMER ROW (vue liste)
// ─────────────────────────────────────────────

class _CustomerRow extends StatefulWidget {
  const _CustomerRow({required this.customer, required this.index});
  final Customer customer;
  final int index;

  @override
  State<_CustomerRow> createState() => _CustomerRowState();
}

class _CustomerRowState extends State<_CustomerRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final color = _avatarColor(widget.customer.fullname);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: _hovered ? AppColors.bgHover : AppColors.bgSurface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: _hovered ? color.withValues(alpha: 0.3) : AppColors.border,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Barre couleur
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 4,
                  color: color.withValues(alpha: _hovered ? 1.0 : 0.5),
                ),
                const SizedBox(width: AppSpacing.md),

                // Avatar
                Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color.withValues(alpha: 0.15),
                    ),
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: Center(
                        child: Text(
                          _initials(widget.customer),
                          style: TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),

                // Nom + ville
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.customer.fullname,
                          style: const TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(FontAwesomeIcons.locationDot,
                                size: 9, color: color.withValues(alpha: 0.7)),
                            const SizedBox(width: 4),
                            Text(
                              widget.customer.city,
                              style: const TextStyle(
                                  fontFamily: 'Sora',
                                  fontSize: 11,
                                  color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Téléphone
                SizedBox(
                  width: 140,
                  child: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(FontAwesomeIcons.phone,
                            size: 9, color: AppColors.textMuted),
                        const SizedBox(width: 4),
                        Text(
                          widget.customer.phone,
                          style: const TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Séparateur vertical
                VerticalDivider(
                    indent: AppSpacing.md,
                    endIndent: AppSpacing.md,
                    width: 1,
                    thickness: 1,
                    color: AppColors.border.withValues(alpha: 0.5)),

                // Actions
                SizedBox(
                  width: 120,
                  child: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _RowActionBtn(
                          icon: FontAwesomeIcons.pen,
                          color: AppColors.accent,
                          tooltip: 'Modifier',
                          onPressed: () => showDialog(
                            context: context,
                            builder: (_) =>
                                CustomerEditForm(customer: widget.customer),
                          ),
                        ),
                        const SizedBox(width: 4),
                        _RowActionBtn(
                          icon: FontAwesomeIcons.trashCan,
                          color: AppColors.danger,
                          tooltip: 'Supprimer',
                          onPressed: () async {
                            final confirmed = await showDeleteConfirmation(
                              context: context,
                              title: 'Supprimer le client',
                              message:
                                  'Voulez-vous supprimer la fiche de ${widget.customer.fullname} ?',
                            );
                            if (confirmed && context.mounted) {
                              context
                                  .read<CustomerBloc>()
                                  .add(CustomerDelete(widget.customer.id));
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  ROW ACTION BUTTON
// ─────────────────────────────────────────────

class _RowActionBtn extends StatefulWidget {
  const _RowActionBtn({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onPressed,
  });
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  State<_RowActionBtn> createState() => _RowActionBtnState();
}

class _RowActionBtnState extends State<_RowActionBtn> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      waitDuration: const Duration(milliseconds: 400),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: _hovered
                  ? widget.color.withValues(alpha: 0.1)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(widget.icon,
                size: 12,
                color: widget.color.withValues(alpha: _hovered ? 1.0 : 0.6)),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  DOT PATTERN PAINTER (décoration bannière)
// ─────────────────────────────────────────────

class _DotPatternPainter extends CustomPainter {
  const _DotPatternPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;

    const spacing = 16.0;
    const radius = 1.5;

    for (double x = spacing; x < size.width; x += spacing) {
      for (double y = spacing; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DotPatternPainter old) => old.color != color;
}
