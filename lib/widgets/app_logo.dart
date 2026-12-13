import 'package:material_ui/material_ui.dart';

/// The BaonBreak logo (lunch box with a smiling heart of steam).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 96});

  final double size;

  static const asset = 'assets/images/logo.png';

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      asset,
      width: size,
      height: size,
      semanticLabel: 'BaonBreak logo',
      filterQuality: FilterQuality.medium,
    );
    if (Theme.of(context).brightness == Brightness.light) return image;
    // On dark backgrounds the logo's black outlines disappear, so give it a
    // light badge.
    return Container(
      padding: EdgeInsets.all(size * 0.08),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F7F3),
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Image.asset(
        asset,
        width: size * 0.84,
        height: size * 0.84,
        semanticLabel: 'BaonBreak logo',
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}
