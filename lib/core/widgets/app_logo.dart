import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Logo officiel (assets/svg/logo.svg), jamais recoloré. [onDark] le pose sur un disque blanc
/// pour qu'il reste lisible sur la couverture verte.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 80, this.onDark = false});
  final double size;
  final bool onDark;
  @override
  Widget build(BuildContext context) {
    final logo = SvgPicture.asset(
      'assets/svg/logo.svg',
      width: size,
      height: size,
      semanticsLabel: 'Logo MaliCompétences',
    );
    if (!onDark) return logo;
    return Container(
      padding: EdgeInsets.all(size * .1),
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: logo,
    );
  }
}
