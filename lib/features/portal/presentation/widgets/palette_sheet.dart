import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/utils/hex_color.dart';
import '../../../floor_plan/domain/entities/element_type.dart';
import '../../../floor_plan/presentation/widgets/plan_painter.dart';
import '../bloc/plan_edit_cubit.dart';
import 'portal_labels.dart';

/// The business's furniture catalogue, grouped by category; picking a type
/// closes the sheet with it.
class PaletteSheet extends StatelessWidget {
  const PaletteSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<PlanEditCubit, PlanEditState>(
      builder: (context, state) {
        Widget body;
        if (state.paletteLoading || (state.palette == null && state.paletteFailure == null)) {
          body = const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()));
        } else if (state.paletteFailure != null) {
          body = Padding(
            padding: const EdgeInsets.all(24),
            child: Text(failureText(l10n, state.paletteFailure!), textAlign: TextAlign.center),
          );
        } else if (state.palette!.isEmpty) {
          body = Padding(padding: const EdgeInsets.all(24), child: Text(l10n.planPaletteEmpty, textAlign: TextAlign.center));
        } else {
          final groups = <String, List<ElementType>>{};
          for (final type in state.palette!) {
            groups.putIfAbsent(type.category, () => []).add(type);
          }
          final order = [...categoryOrder.where(groups.containsKey), ...groups.keys.where((k) => !categoryOrder.contains(k))];
          body = ListView(
            shrinkWrap: true,
            children: [
              for (final category in order) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Text(categoryLabel(l10n, category), style: Theme.of(context).textTheme.titleSmall),
                ),
                for (final type in groups[category]!)
                  ListTile(
                    leading: _TypeIcon(type: type),
                    title: Text(type.label),
                    subtitle: Text('${type.defaultW.round()} × ${type.defaultH.round()} cm'),
                    onTap: () => Navigator.of(context).pop(type),
                  ),
              ],
            ],
          );
        }
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.planAdd, style: Theme.of(context).textTheme.titleMedium),
              Flexible(child: body),
            ],
          ),
        );
      },
    );
  }
}

class _TypeIcon extends StatelessWidget {
  final ElementType type;

  const _TypeIcon({required this.type});

  @override
  Widget build(BuildContext context) {
    final path = PlanPainter.iconPath(type.icon);
    final color = parseHexColor(type.stroke) ?? Theme.of(context).colorScheme.onSurface;
    if (path != null) {
      return SizedBox(width: 32, height: 32, child: CustomPaint(painter: _IconPainter(path, color)));
    }
    final IconData icon = switch (type.kind) {
      'circle' || 'ellipse' => Icons.circle_outlined,
      'polyline' => Icons.horizontal_rule,
      'polygon' => Icons.change_history,
      'text' => Icons.text_fields,
      _ => Icons.crop_square,
    };
    return Icon(icon, color: color);
  }
}

class _IconPainter extends CustomPainter {
  final Path path;
  final Color color;

  _IconPainter(this.path, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_IconPainter old) => old.path != path || old.color != color;
}
