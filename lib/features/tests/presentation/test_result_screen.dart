import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/app/theme/app_typography.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/utils/date_format.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/reveal.dart';
import 'package:mlc_mobile/core/widgets/stamp_badge.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/core/widgets/status_badge.dart';
import 'package:mlc_mobile/features/tests/domain/test_numerique_models.dart';
import 'package:mlc_mobile/features/tests/presentation/test_numerique_providers.dart';

/// Résultat d'un test : score, tampon (« Résultat favorable » ou « À retenter ») et suite logique.
class TestResultScreen extends ConsumerWidget {
  const TestResultScreen({super.key, this.id, this.result});
  final String? id;
  final ResultatTest? result;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final testId = id;
    if (testId == null || testId.isEmpty) {
      return const Scaffold(body: ErrorView(error: NotFoundFailure()));
    }
    final submittedResult = result;
    Widget corps;
    if (submittedResult != null && submittedResult.testId == testId) {
      corps = _ResultContent(result: submittedResult);
    } else {
      corps = AsyncValueView<List<ResultatTest>>(
        value: ref.watch(testResultsProvider),
        onRetry: () => ref.invalidate(testResultsProvider),
        isEmpty: (items) => !items.any((e) => e.testId == testId),
        emptyMessage: 'Aucun résultat disponible pour ce test.',
        data: (items) {
          final matches = items.where((e) => e.testId == testId).toList()
            ..sort((a, b) => b.date.compareTo(a.date));
          return _ResultContent(result: matches.first);
        },
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Résultat du test'),
        leading: IconButton(
          tooltip: 'Fermer',
          icon: const Icon(AppIcons.close),
          onPressed: () => context.go('/tests'),
        ),
      ),
      body: corps,
    );
  }
}

class _ResultContent extends StatelessWidget {
  const _ResultContent({required this.result});
  final ResultatTest result;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final reussi = result.passed;
    final couleur = reussi ? AppColors.green : AppColors.goldDeep;
    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppSpace.inset(context),
        AppSpace.lg,
        AppSpace.inset(context),
        AppSpace.xxl,
      ),
      children: [
        Reveal(
          child: Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: result.score / 100),
              duration:
                  (MediaQuery.maybeOf(context)?.disableAnimations ?? false)
                  ? Duration.zero
                  : const Duration(milliseconds: 900),
              curve: AppMotion.enter,
              builder: (_, v, _) => SizedBox(
                width: 168,
                height: 168,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: v,
                      strokeWidth: 12,
                      strokeCap: StrokeCap.round,
                      backgroundColor: AppColors.border,
                      color: reussi ? AppColors.gold : AppColors.goldSoft,
                    ),
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${result.score.toStringAsFixed(0)}%',
                            style: TextStyle(
                              fontFamily: AppFonts.display,
                              fontSize: 44,
                              fontWeight: FontWeight.w600,
                              color: couleur,
                            ),
                          ),
                          Text(
                            'Score',
                            style: text.labelMedium?.copyWith(
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpace.md),
        Center(
          child: StampBadge(
            large: true,
            label: reussi ? 'Résultat favorable' : 'À retenter',
            icon: reussi ? Icons.task_alt_rounded : Icons.refresh_rounded,
            tone: reussi ? BadgeTone.success : BadgeTone.accent,
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        Text(
          reussi ? 'Bravo, vous avez réussi !' : 'Pas encore cette fois',
          textAlign: TextAlign.center,
          style: text.headlineSmall,
        ),
        const SizedBox(height: AppSpace.xs),
        Text(
          reussi
              ? 'Votre compétence porte maintenant le badge « Compétence testée » et ce test a été ajouté comme preuve. '
                    'Ce n’est pas une certification officielle : un centre agréé peut la valider.'
              : 'Il faut au moins 60 % pour réussir. Aucune preuve n’a été ajoutée ; révisez et retentez le test.',
          textAlign: TextAlign.center,
          style: text.bodyMedium?.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: AppSpace.md),
        AppCard(
          tone: AppCardTone.soft,
          child: Row(
            children: [
              const Icon(AppIcons.calendar, color: AppColors.green, size: 20),
              const SizedBox(width: AppSpace.xs),
              Text(
                'Passé le ${formatDateFr(result.date)}',
                style: text.bodyMedium,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        if (result.proofId != null && result.proofId!.isNotEmpty) ...[
          AppButton(
            label: 'Voir la preuve',
            icon: AppIcons.preuves,
            onPressed: () => context.push('/preuves/${result.proofId!}'),
          ),
          const SizedBox(height: AppSpace.sm),
          AppButton(
            label: 'Faire valider par un centre',
            variant: AppButtonVariant.tonal,
            onPressed: () => context.push('/validations/demander'),
          ),
        ] else
          AppButton(
            label: 'Retenter le test',
            icon: Icons.refresh_rounded,
            onPressed: () => context.go('/tests/${result.testId}'),
          ),
        const SizedBox(height: AppSpace.sm),
        AppButton(
          label: 'Voir mes compétences',
          variant: AppButtonVariant.ghost,
          onPressed: () => context.go('/competences'),
        ),
      ],
    );
  }
}
