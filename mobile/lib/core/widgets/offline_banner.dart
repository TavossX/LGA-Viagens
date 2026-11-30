import 'package:material_ui/material_ui.dart';

import '../theme/lga_colors.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: LgaColors.brand50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: LgaColors.brand100),
      ),
      child: const Row(
        children: [
          Icon(Icons.cloud_off_rounded, size: 18, color: LgaColors.brand700),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Modo Offline — Dados salvos',
              style: TextStyle(
                fontFamily: 'Funnel Sans',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: LgaColors.brand800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
