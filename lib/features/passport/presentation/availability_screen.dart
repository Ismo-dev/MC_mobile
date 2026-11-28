import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/app_banner.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/core/utils/snackbars.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/selectable_option_card.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/features/passport/domain/passport_models.dart';
import 'package:mlc_mobile/features/passport/presentation/passport_providers.dart';

/// Route : /passeport/disponibilite
class AvailabilityScreen extends ConsumerWidget {
  const AvailabilityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(passportProvider)
      .when(
        skipLoadingOnReload: true,
        loading: () =>
            Scaffold(appBar: AppBar(), body: const LoadingView(lines: 3)),
        error: (e, _) => Scaffold(
          appBar: AppBar(),
          body: ErrorView(
            error: e,
            onRetry: () => ref.invalidate(passportProvider),
          ),
        ),
        data: (c) => _AvailabilityForm(initial: c),
      );
}

class _AvailabilityForm extends ConsumerStatefulWidget {
  const _AvailabilityForm({required this.initial});
  final Citoyen initial;

  @override
  ConsumerState<_AvailabilityForm> createState() => _AvailabilityFormState();
}

class _AvailabilityFormState extends ConsumerState<_AvailabilityForm> {
  late Disponibilite _value = widget.initial.disponibilite;
  late bool _prestations = widget.initial.prestationsLocales;

  static String _description(Disponibilite d) => switch (d) {
    Disponibilite.disponible =>
      'Les organisations peuvent vous contacter dès maintenant.',
    Disponibilite.bientot =>
      'Vous serez disponible prochainement (fin de formation, de contrat…).',
    Disponibilite.indisponible =>
      'Vous ne souhaitez pas être contacté pour le moment.',
  };

  bool get _modifie =>
      _value != widget.initial.disponibilite ||
      _prestations != widget.initial.prestationsLocales;

  Future<void> _save() async {
    final ok = await ref
        .read(passportActionsProvider.notifier)
        .updateDisponibilite(_value, prestationsLocales: _prestations);
    if (!ok || !mounted) return;
    showSuccess(context, 'Disponibilité enregistrée.');
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final actions = ref.watch(passportActionsProvider);
    final busy = actions.isLoading;
    final text = Theme.of(context).textTheme;
    return AppPage(
      title: 'Disponibilité',
      subtitle: 'Dites aux organisations quand vous joindre.',
      bottomBar: BottomActionBar(
        child: AppButton(
          label: 'Enregistrer',
          onPressed: _modifie ? _save : null,
          isLoading: busy,
        ),
      ),
      slivers: [
        SliverBody(
          spacing: AppSpace.sm,
          children: [
            for (final d in Disponibilite.values)
              SelectableOptionCard(
                title: d.label,
                description: _description(d),
                selected: _value == d,
                onTap: busy ? null : () => setState(() => _value = d),
              ),
            const SizedBox(height: AppSpace.md),
            AppCard(
              tone: _prestations ? AppCardTone.soft : AppCardTone.plain,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Disponible pour prestations locales',
                          style: text.titleMedium,
                        ),
                      ),
                      Switch(
                        value: _prestations,
                        onChanged: busy
                            ? null
                            : (v) => setState(() => _prestations = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.xxs),
                  Text(
                    'Les habitants de votre commune qui cherchent un artisan pourront vous trouver et vous appeler directement. '
                    'Seuls vos savoir-faire testés ou validés sont montrés.',
                    style: text.bodySmall?.copyWith(color: AppColors.muted),
                  ),
                ],
              ),
            ),
            if (actions.hasError) FormErrorBanner(error: actions.error!),
          ],
        ),
      ],
    );
  }
}
