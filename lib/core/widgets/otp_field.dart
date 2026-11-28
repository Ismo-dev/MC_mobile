import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_theme.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/app/theme/app_typography.dart';

/// Saisie d'un code à [length] chiffres : un seul champ (collage et remplissage automatique SMS),
/// affiché en cases. [onCompleted] est appelé dès que le code est complet.
class OtpField extends StatefulWidget {
  const OtpField({
    super.key,
    required this.controller,
    this.length = 6,
    this.onCompleted,
    this.errorText,
    this.autofocus = true,
  });
  final TextEditingController controller;
  final int length;
  final ValueChanged<String>? onCompleted;
  final String? errorText;
  final bool autofocus;

  @override
  State<OtpField> createState() => _OtpFieldState();
}

class _OtpFieldState extends State<OtpField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
    _focus.addListener(() => setState(() {}));
  }

  void _changed() {
    setState(() {});
    final v = widget.controller.text;
    if (v.length == widget.length) widget.onCompleted?.call(v);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final code = widget.controller.text;
    final hasError = widget.errorText != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            // Champ réel, invisible : clavier numérique, collage, remplissage automatique.
            Opacity(
              opacity: 0,
              child: TextField(
                controller: widget.controller,
                focusNode: _focus,
                autofocus: widget.autofocus,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(widget.length),
                ],
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  filled: false,
                ),
              ),
            ),
            Positioned.fill(
              child: GestureDetector(
                onTap: () => _focus.requestFocus(),
                child: Semantics(
                  label:
                      'Code à ${widget.length} chiffres, ${code.length} saisis',
                  textField: true,
                  child: Row(
                    children: [
                      for (var i = 0; i < widget.length; i++) ...[
                        if (i > 0) const SizedBox(width: AppSpace.xs),
                        Expanded(
                          child: _Box(
                            char: i < code.length ? code[i] : '',
                            active: _focus.hasFocus && i == code.length,
                            error: hasError,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        if (hasError) ...[
          const SizedBox(height: AppSpace.xs),
          Text(
            widget.errorText!,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.error),
          ),
        ],
      ],
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({required this.char, required this.active, required this.error});
  final String char;
  final bool active;
  final bool error;
  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: AppMotion.fast,
    height: 58,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: active ? AppColors.card : AppColors.mist,
      borderRadius: BorderRadius.circular(AppRadius.field),
      border: Border.all(
        color: error
            ? AppColors.error
            : active
            ? AppColors.green
            : AppColors.mist,
        width: 1.6,
      ),
    ),
    child: Text(
      char,
      style: const TextStyle(
        fontFamily: AppFonts.display,
        fontSize: 26,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
