import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_banner.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';

/// Écran de formulaire standard : grand titre, champs espacés, erreur en bandeau,
/// bouton d'envoi fixe en bas (toujours atteignable au pouce, même clavier ouvert).
class FormScaffold extends StatelessWidget {
  const FormScaffold({
    super.key,
    required this.title,
    required this.formKey,
    required this.children,
    required this.submitLabel,
    required this.onSubmit,
    this.isLoading = false,
    this.error,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final GlobalKey<FormState> formKey;
  final List<Widget> children;
  final String submitLabel;
  final VoidCallback onSubmit;
  final bool isLoading;

  /// Erreur de la dernière soumission (affichée via [failureMessage], jamais brute).
  final Object? error;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: AppPage(
        title: title,
        subtitle: subtitle,
        bottomBar: BottomActionBar(
          child: AppButton(
            label: submitLabel,
            onPressed: onSubmit,
            isLoading: isLoading,
          ),
        ),
        slivers: [
          SliverToBoxAdapter(
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpace.xs),
                  for (final c in children) ...[
                    c,
                    const SizedBox(height: AppSpace.md),
                  ],
                  if (error != null) FormErrorBanner(error: error!),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
