import 'package:flutter/material.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_avatar.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/espace_couverture.dart';
import 'package:mlc_mobile/core/widgets/reveal.dart';
import 'package:mlc_mobile/core/widgets/section_header.dart';
import 'package:mlc_mobile/core/widgets/stamp_badge.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/core/widgets/status_badge.dart';
import 'package:mlc_mobile/features/agent/presentation/agent_providers.dart';

/// Accueil de l'agent de terrain : inscrire un citoyen, puis suivre les consentements de la session.
class AgentHomeScreen extends ConsumerWidget {
  const AgentHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inscriptions = ref.watch(inscriptionsDuJourProvider);
    final actifs = inscriptions.where((i) => i.enrolement.actif).length;
    final text = Theme.of(context).textTheme;
    return EspaceAccueil(
      surTitre: 'Espace agent de terrain',
      titre: 'Inscriptions',
      trailing: RoundIconButton(
        icon: AppIcons.notifications,
        tooltip: 'Notifications',
        onPressed: () => context.push('/notifications'),
      ),
      couverture: Reveal(
        child: CarteVedette(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ChiffresVedette(
                titre: 'Cette session',
                chiffres: [
                  ('${inscriptions.length}', 'Inscrits'),
                  ('$actifs', 'Consentis'),
                  ('${inscriptions.length - actifs}', 'En attente'),
                ],
              ),
              const SizedBox(height: AppSpace.lg),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: AppColors.anthracite,
                ),
                onPressed: () => context.push('/agent/inscription'),
                icon: const Icon(AppIcons.add),
                label: const Text('Inscrire un citoyen'),
              ),
            ],
          ),
        ),
      ),
      children: [
        Text(
          'Saisissez l’identité du citoyen avec lui. Il reçoit un code par WhatsApp ou SMS : '
          'ce code, qu’il vous dicte, prouve son accord.',
          style: text.bodyMedium?.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: AppSpace.xl),
        const SectionHeader(title: 'Inscriptions de la session'),
        if (inscriptions.isEmpty)
          const EmptyView(
            icon: AppIcons.person,
            title: 'Aucune inscription pour l’instant',
            message: 'Les citoyens inscrits pendant cette session apparaîtront ici, avec l’état de leur consentement.',
          )
        else
          for (var i = 0; i < inscriptions.length; i++) ...[
            Reveal(
              index: i,
              child: _LigneInscription(inscription: inscriptions[i]),
            ),
            const SizedBox(height: AppSpace.sm),
          ],
        const SizedBox(height: AppSpace.sm),
        Text(
          'Par confidentialité, cette liste n’est gardée que le temps de la session.',
          style: text.bodySmall?.copyWith(color: AppColors.muted),
        ),
      ],
    );
  }
}

class _LigneInscription extends StatelessWidget {
  const _LigneInscription({required this.inscription});
  final InscriptionDuJour inscription;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final e = inscription.enrolement;
    return AppCard(
      onTap: e.actif
          ? null
          : () => context.push('/agent/inscription', extra: inscription),
      child: Row(
        children: [
          AppAvatar(name: inscription.nomComplet, size: 44),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  inscription.nomComplet,
                  style: text.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (e.codeEnvoyeA != null)
                  Text(
                    'Code envoyé au ${e.codeEnvoyeA}',
                    style: text.labelSmall?.copyWith(color: AppColors.muted),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.xs),
          e.actif
              ? const StampBadge(
                  label: 'Consenti',
                  icon: Icons.verified_rounded,
                  tone: BadgeTone.success,
                )
              : const StampBadge(
                  label: 'Code à saisir',
                  icon: Icons.hourglass_top_rounded,
                  tone: BadgeTone.accent,
                ),
        ],
      ),
    );
  }
}
