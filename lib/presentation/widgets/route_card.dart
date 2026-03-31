import 'package:flutter/material.dart';

import '../../domain/entities/route_entity.dart';

class RouteCard extends StatefulWidget {
  const RouteCard({
    super.key,
    required this.route,
    required this.canManageRoutes,
    required this.onTap,
    this.onEdit,
    this.onDelete,
    this.onMoreActions,
  });

  final RouteEntity route;
  final bool canManageRoutes;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onMoreActions;

  @override
  State<RouteCard> createState() => _RouteCardState();
}

class _RouteCardState extends State<RouteCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final hasApiId = widget.route.id.trim().isNotEmpty;
    final rawCode = (widget.route.code ?? '').trim();
    final codeLabel = rawCode.isNotEmpty
        ? rawCode
        : (hasApiId ? 'ID ${widget.route.id}' : 'Sin ID API');
    final dateText = (widget.route.date ?? '').trim();

    final displayName = (widget.route.name ?? '').trim().isNotEmpty
        ? widget.route.name!.trim()
        : (rawCode.isNotEmpty ? rawCode : 'Ruta');

    final canEditDelete =
        widget.canManageRoutes && widget.onEdit != null && widget.onDelete != null;
    final canMoreActions = widget.canManageRoutes && widget.onMoreActions != null;

    return AnimatedScale(
      duration: const Duration(milliseconds: 140),
      scale: _pressed ? 0.985 : 1,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(_RouteCardStyles.cardRadius),
          boxShadow: const [_RouteCardStyles.softShadow],
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(_RouteCardStyles.cardRadius),
            onTap: widget.onTap,
            onHighlightChanged: (value) {
              if (_pressed != value) {
                setState(() {
                  _pressed = value;
                });
              }
            },
            child: Padding(
              padding: const EdgeInsets.all(_RouteCardStyles.space16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: const Color(0x140F766E),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.alt_route,
                          color: Color(0xFF0F766E),
                        ),
                      ),
                      const SizedBox(width: _RouteCardStyles.space12),
                      Expanded(
                        child: Text(
                          displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                      const SizedBox(width: _RouteCardStyles.space8),
                      _StatusBadge(status: widget.route.status),
                    ],
                  ),
                  const SizedBox(height: _RouteCardStyles.space12),
                  _MetaItem(
                    icon: Icons.calendar_today_outlined,
                    text: dateText.isNotEmpty ? dateText : 'Sin fecha',
                  ),
                  const SizedBox(height: _RouteCardStyles.space8),
                  _MetaItem(
                    icon: Icons.qr_code_2_outlined,
                    text: codeLabel,
                  ),
                  const SizedBox(height: _RouteCardStyles.space12),
                  Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: widget.onTap,
                        icon: const Icon(Icons.visibility_outlined),
                        label: const Text('Ver detalle'),
                      ),
                      const Spacer(),if (canEditDelete)
                        IconButton(
                          tooltip: 'Eliminar',
                          onPressed: widget.onDelete,
                          icon: const Icon(Icons.delete_outline),
                        ),
                      if (canMoreActions)
                        IconButton(
                          tooltip: 'Mas acciones',
                          onPressed: widget.onMoreActions,
                          icon: const Icon(Icons.more_horiz),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RouteCardStyles {
  static const double space8 = 8;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double cardRadius = 16;

  static const BoxShadow softShadow = BoxShadow(
    color: Color(0x14000000),
    blurRadius: 16,
    offset: Offset(0, 6),
  );
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final normalized = status.trim().toUpperCase();

    Color backgroundColor;
    Color textColor;
    String label;

    switch (normalized) {
      case 'PENDIENTE':
      case 'ASIGNADA':
        backgroundColor = const Color(0xFFFDEAD7);
        textColor = const Color(0xFFB45309);
        label = normalized == 'ASIGNADA' ? 'Asignada' : 'Pendiente';
        break;
      case 'EN_PROGRESO':
        backgroundColor = const Color(0xFFDBEAFE);
        textColor = const Color(0xFF1D4ED8);
        label = 'En progreso';
        break;
      case 'COMPLETADA':
        backgroundColor = const Color(0xFFDCFCE7);
        textColor = const Color(0xFF15803D);
        label = 'Completada';
        break;
      case 'CANCELADA':
        backgroundColor = const Color(0xFFFEE2E2);
        textColor = const Color(0xFFB91C1C);
        label = 'Cancelada';
        break;
      default:
        backgroundColor = const Color(0xFFE5E7EB);
        textColor = const Color(0xFF4B5563);
        label = status;
        break;
    }

    return Chip(
      label: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
      backgroundColor: backgroundColor,
      side: BorderSide.none,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 15,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
