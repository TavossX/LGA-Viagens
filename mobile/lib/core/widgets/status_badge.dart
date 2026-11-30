import 'package:material_ui/material_ui.dart';

import '../utils/labels.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.visual, this.icon});

  final StatusVisual visual;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: visual.background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: visual.foreground),
            const SizedBox(width: 4),
          ],
          Text(
            visual.label,
            style: TextStyle(
              fontFamily: 'Funnel Sans',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: visual.foreground,
            ),
          ),
        ],
      ),
    );
  }
}
