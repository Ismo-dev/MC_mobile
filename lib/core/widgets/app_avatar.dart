import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_typography.dart';

/// Avatar : photo si disponible ([image]), sinon initiales sur fond or pâle.
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.name,
    this.image,
    this.size = 48,
    this.ring = false,
  });
  final String name;
  final ImageProvider? image;
  final double size;

  /// Anneau or autour (profil vérifié, en-tête).
  final bool ring;

  static String initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    final first = parts.first.characters.first;
    final last = parts.length > 1 ? parts.last.characters.first : '';
    return (first + last).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final avatar = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.goldSoft,
        image: image == null
            ? null
            : DecorationImage(image: image!, fit: BoxFit.cover),
      ),
      child: image != null
          ? null
          : Text(
              initials(name),
              style: TextStyle(
                fontFamily: AppFonts.display,
                fontSize: size * .38,
                fontWeight: FontWeight.w600,
                color: AppColors.goldDeep,
              ),
            ),
    );
    return Semantics(
      image: true,
      label: 'Photo de $name',
      child: ring
          ? Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.gold,
              ),
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
                child: avatar,
              ),
            )
          : avatar,
    );
  }
}
