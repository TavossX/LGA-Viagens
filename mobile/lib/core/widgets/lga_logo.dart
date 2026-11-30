import 'package:material_ui/material_ui.dart';

class LgaLogo extends StatelessWidget {
  const LgaLogo({
    super.key,
    this.onDark = false,
    this.height = 32,
    this.vertical = false,
  });

  final bool onDark;
  final double height;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final asset = vertical
        ? (onDark
              ? 'assets/branding/lga-logo-vertical-white.png'
              : 'assets/branding/lga-logo-vertical-blue.png')
        : (onDark
              ? 'assets/branding/lga-logo-horizontal-white.png'
              : 'assets/branding/lga-logo-horizontal-blue.png');

    return Image.asset(
      asset,
      height: height,
      fit: BoxFit.contain,
      semanticLabel: 'LGA Viagens',
    );
  }
}
