import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';

/// « Renvoyer le code » avec compte à rebours (le serveur impose une minute entre deux envois).
class ResendCodeButton extends StatefulWidget {
  const ResendCodeButton({
    super.key,
    required this.onResend,
    this.startCooldown = true,
    this.cooldown = 60,
  });

  /// Renvoie true si le code est parti (le compte à rebours repart alors).
  final Future<bool> Function() onResend;
  final bool startCooldown;
  final int cooldown;

  @override
  State<ResendCodeButton> createState() => _ResendCodeButtonState();
}

class _ResendCodeButtonState extends State<ResendCodeButton> {
  int _restant = 0;
  bool _envoi = false;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    if (widget.startCooldown) _demarrer();
  }

  void _demarrer() {
    _t?.cancel();
    setState(() => _restant = widget.cooldown);
    _t = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _restant--);
      if (_restant <= 0) t.cancel();
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  Future<void> _tap() async {
    setState(() => _envoi = true);
    final ok = await widget.onResend();
    if (!mounted) return;
    setState(() => _envoi = false);
    if (ok) _demarrer();
  }

  @override
  Widget build(BuildContext context) {
    final attente = _restant > 0;
    final mm = (_restant ~/ 60).toString();
    final ss = (_restant % 60).toString().padLeft(2, '0');
    return TextButton.icon(
      onPressed: attente || _envoi ? null : _tap,
      icon: _envoi
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(
              AppIcons.refresh,
              size: 18,
              color: attente ? AppColors.muted : AppColors.green,
            ),
      label: Text(
        attente ? 'Renvoyer le code dans $mm:$ss' : 'Renvoyer le code',
      ),
    );
  }
}
