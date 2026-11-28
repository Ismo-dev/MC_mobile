import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_theme.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/media/secure_image.dart';
import 'package:mlc_mobile/core/widgets/app_avatar.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/app_list_tile.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:mlc_mobile/core/widgets/reveal.dart';
import 'package:mlc_mobile/core/widgets/section_header.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/features/competences/presentation/competences_providers.dart';
import 'package:mlc_mobile/features/passport/domain/passport_models.dart';
import 'package:mlc_mobile/features/passport/domain/profile_completion.dart';
import 'package:mlc_mobile/features/passport/presentation/passport_providers.dart';
import 'package:mlc_mobile/shared/widgets/competence_card.dart';
import 'package:mlc_mobile/shared/widgets/disponibilite_badge.dart';

/// Le passeport, sur fond blanc : carte d'identité (photo, nom, numéro, lieu, disponibilité),
/// étapes restantes, compétences, parcours et profil.
class PassportScreen extends ConsumerWidget {
  const PassportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(passportProvider);
    return value.when(
      loading: () => const Scaffold(body: SafeArea(child: LoadingView())),
      error: (e, _) => Scaffold(
        body: SafeArea(
          child: ErrorView(
            error: e,
            onRetry: () => ref.invalidate(passportProvider),
          ),
        ),
      ),
      data: (c) => AppPage(
        title: 'Mon passeport',
        showBack: false,
        actions: [
          RoundIconButton(
            icon: AppIcons.edit,
            tooltip: 'Modifier mon profil',
            onPressed: () => context.push('/passeport/profil'),
          ),
        ],
        onRefresh: () async {
          ref.invalidate(competencesProvider);
          ref.invalidate(passportProvider);
          await ref.read(passportProvider.future);
        },
        slivers: [
          SliverBody(
            spacing: 0,
            children: [
              Reveal(child: _PageIdentite(citoyen: c)),
              const _Completude(),
              const SizedBox(height: AppSpace.xl),
              const _Competences(),
              const SizedBox(height: AppSpace.xl),
              const _Parcours(),
              const SizedBox(height: AppSpace.lg),
              const _Profil(),
            ],
          ),
        ],
      ),
    );
  }
}

/// Carte d'identité du passeport : photo, nom, numéro, puis lieu et disponibilité (modifiables).
class _PageIdentite extends ConsumerWidget {
  const _PageIdentite({required this.citoyen});
  final Citoyen citoyen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.md + 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Semantics(
                button: true,
                label: 'Changer ma photo',
                child: GestureDetector(
                  onTap: () => context.push('/passeport/profil'),
                  child: AppAvatar(
                    name: citoyen.nomComplet,
                    image: imageDepuisUrl(ref, citoyen.photoUrl),
                    size: 68,
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(citoyen.nomComplet, style: text.titleLarge),
                    const SizedBox(height: AppSpace.xxs),
                    _Numero(code: citoyen.codePasseport),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          const Divider(),
          const SizedBox(height: AppSpace.xs),
          _Ligne(
            icon: AppIcons.location,
            label: _lieu(citoyen),
            onTap: () => context.push('/passeport/localisation'),
          ),
          _Ligne(
            icon: Icons.circle,
            iconColor: disponibiliteColor(citoyen.disponibilite),
            label: citoyen.disponibilite.label,
            onTap: () => context.push('/passeport/disponibilite'),
          ),
        ],
      ),
    );
  }
}

/// Numéro du passeport, en caractères espacés, copiable d'un appui long.
class _Numero extends StatelessWidget {
  const _Numero({required this.code});
  final String code;
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Numéro de passeport $code',
    hint: 'Appui long pour copier',
    excludeSemantics: true,
    child: GestureDetector(
      onLongPress: () {
        Clipboard.setData(ClipboardData(text: code));
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Numéro copié.')));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.xs,
          vertical: 3,
        ),
        decoration: BoxDecoration(
          color: AppColors.goldSoft,
          borderRadius: BorderRadius.circular(AppRadius.badge),
        ),
        child: Text(
          'N° $code',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: AppColors.goldDeep,
            letterSpacing: 1.4,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ),
  );
}

/// Ligne modifiable de la carte d'identité (lieu, disponibilité).
class _Ligne extends StatelessWidget {
  const _Ligne({
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? iconColor;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(AppRadius.badge),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Row(
        children: [
          SizedBox(
            width: 20,
            child: Icon(
              icon,
              size: icon == Icons.circle ? 10 : 18,
              color: iconColor ?? AppColors.muted,
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const Icon(AppIcons.chevron, color: AppColors.muted, size: 20),
        ],
      ),
    ),
  );
}

/// Étapes restantes pour compléter le passeport (rien n'est affiché une fois complet).
class _Completude extends ConsumerWidget {
  const _Completude();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final c = ref.watch(profileCompletionProvider).asData?.value;
    if (c == null || c.isComplete) return const SizedBox.shrink();
    final restantes = c.steps.where((s) => !s.done).toList();
    final pourcent = (c.ratio * 100).round();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.md),
      child: AppCard(
        tone: AppCardTone.soft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Complétez votre passeport',
                    style: text.titleSmall,
                  ),
                ),
                Text(
                  '$pourcent\u00a0%',
                  style: text.labelLarge?.copyWith(color: AppColors.goldDeep),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.xs),
            Semantics(
              label: 'Passeport complété à $pourcent pour cent',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: c.ratio,
                  minHeight: 6,
                  color: AppColors.gold,
                  backgroundColor: AppColors.border,
                ),
              ),
            ),
            const SizedBox(height: AppSpace.xs),
            Text(
              'Un profil complet est visible des organisations qui recrutent.',
              style: text.bodySmall?.copyWith(color: AppColors.muted),
            ),
            const SizedBox(height: AppSpace.xs),
            for (final s in restantes) _Etape(step: s),
          ],
        ),
      ),
    );
  }
}

class _Etape extends StatelessWidget {
  const _Etape({required this.step});
  final CompletionStep step;
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      checked: step.done,
      child: InkWell(
        onTap: step.done ? null : () => context.push(step.route),
        borderRadius: BorderRadius.circular(AppRadius.badge),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              AnimatedContainer(
                duration: AppMotion.base,
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: step.done ? AppColors.green : AppColors.card,
                  border: Border.all(
                    color: step.done ? AppColors.green : AppColors.gold,
                    width: 2,
                  ),
                ),
                child: step.done
                    ? const Icon(AppIcons.check, size: 16, color: Colors.white)
                    : null,
              ),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: Text(
                  step.done ? step.title : step.hint,
                  style: step.done
                      ? text.bodyMedium?.copyWith(color: AppColors.muted)
                      : text.titleSmall,
                ),
              ),
              if (!step.done)
                const Icon(AppIcons.chevron, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _Competences extends ConsumerWidget {
  const _Competences();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final comps = ref.watch(competencesProvider);
    final n = comps.asData?.value.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Mes compétences',
          actionLabel: n == null || n == 0 ? null : 'Tout voir ($n)',
          onAction: () => context.push('/competences'),
        ),
        comps.when(
          loading: () => const SkeletonCard(),
          error: (e, _) => SizedBox(
            height: 220,
            child: ErrorView(
              error: e,
              onRetry: () => ref.invalidate(competencesProvider),
            ),
          ),
          data: (items) => items.isEmpty
              ? AppCard(
                  tone: AppCardTone.soft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Votre premier pas',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Déclarez ce que vous savez faire : un métier, un savoir-faire, appris à l’école ou sur le terrain.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppSpace.md),
                      AppButton(
                        label: 'Déclarer une compétence',
                        icon: AppIcons.add,
                        expand: false,
                        onPressed: () => context.push('/competences/ajouter'),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    for (var i = 0; i < items.length && i < 3; i++) ...[
                      if (i > 0) const SizedBox(height: AppSpace.sm),
                      Reveal(
                        index: i,
                        child: CompetenceCard(
                          item: items[i],
                          onTap: () =>
                              context.push('/competences/${items[i].id}'),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpace.sm),
                    AppButton(
                      label: 'Déclarer une compétence',
                      icon: AppIcons.add,
                      variant: AppButtonVariant.tonal,
                      onPressed: () => context.push('/competences/ajouter'),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// Ce qui appuie les compétences : expériences, réalisations, preuves, validations, tests.
class _Parcours extends StatelessWidget {
  const _Parcours();
  @override
  Widget build(BuildContext context) => AppListGroup(
    title: 'Mon parcours',
    children: [
      AppListTile(
        icon: AppIcons.experiences,
        title: 'Expériences',
        subtitle: 'Emplois, stages, apprentissages',
        onTap: () => context.push('/experiences'),
      ),
      AppListTile(
        icon: AppIcons.portfolio,
        title: 'Portfolio',
        subtitle: 'Photos et vidéos de vos réalisations',
        onTap: () => context.push('/portfolio'),
      ),
      AppListTile(
        icon: AppIcons.preuves,
        title: 'Preuves',
        subtitle: 'Diplômes, attestations, certificats',
        onTap: () => context.push('/preuves'),
      ),
      AppListTile(
        icon: AppIcons.validations,
        title: 'Validations',
        subtitle: 'Demandes en cours et décisions',
        onTap: () => context.push('/validations'),
      ),
      AppListTile(
        icon: AppIcons.tests,
        title: 'Tests numériques',
        subtitle: 'QCM chronométrés',
        onTap: () => context.push('/tests'),
      ),
    ],
  );
}

class _Profil extends StatelessWidget {
  const _Profil();
  @override
  Widget build(BuildContext context) => AppListGroup(
    title: 'Mon profil',
    children: [
      AppListTile(
        icon: AppIcons.person,
        title: 'Identité et photo',
        onTap: () => context.push('/passeport/profil'),
      ),
      AppListTile(
        icon: AppIcons.location,
        title: 'Lieu de vie',
        onTap: () => context.push('/passeport/localisation'),
      ),
      AppListTile(
        icon: AppIcons.clock,
        title: 'Disponibilité',
        onTap: () => context.push('/passeport/disponibilite'),
      ),
      AppListTile(
        icon: Icons.picture_as_pdf_outlined,
        iconColor: AppColors.goldDeep,
        iconBackground: AppColors.goldSoft,
        title: 'Générer mon CV PDF',
        subtitle: 'À partir de votre passeport',
        onTap: () => context.push('/passeport/cv'),
      ),
    ],
  );
}

/// « Commune IV, Bamako · Badalabougou », ou pour la diaspora « Vit à l’étranger (FR) · Ségou ».
String _lieu(Citoyen c) {
  if (c.diaspora) {
    final pays = c.paysResidence == null
        ? 'à l’étranger'
        : 'à l’étranger (${c.paysResidence})';
    return c.territoireInterventionNom == null
        ? 'Vit $pays'
        : 'Vit $pays · ${c.territoireInterventionNom}';
  }
  if (c.commune == null) return 'Indiquer mon lieu de vie';
  return c.quartierNom == null
      ? c.commune!.fullLabel
      : '${c.commune!.nom} · ${c.quartierNom}';
}
