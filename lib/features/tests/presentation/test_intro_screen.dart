import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_theme.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/widgets/app_banner.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/features/tests/domain/test_numerique_models.dart';
import 'package:mlc_mobile/features/tests/presentation/test_numerique_providers.dart';

/// Présentation d'un test et de ses règles avant de lancer le chronomètre.
class TestIntroScreen extends ConsumerStatefulWidget {
  const TestIntroScreen({super.key, this.id});
  final String? id;
  @override
  ConsumerState<TestIntroScreen> createState() => _TestIntroScreenState();
}

class _TestIntroScreenState extends ConsumerState<TestIntroScreen> {
  bool _demarrage = false;
  Object? _erreur;

  Future<void> _commencer(String testId) async {
    setState(() {
      _demarrage = true;
      _erreur = null;
    });
    try {
      final session = await ref
          .read(testNumeriqueRepositoryProvider)
          .startSession(testId);
      if (!mounted) return;
      ref.read(testRunProvider(testId).notifier).state = TestRun(
        session: session,
      );
      context.go('/tests/$testId/question');
    } on AppFailure catch (e) {
      if (mounted) setState(() => _erreur = e);
    } finally {
      if (mounted) setState(() => _demarrage = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final testId = widget.id;
    if (testId == null || testId.isEmpty) {
      return const Scaffold(body: ErrorView(error: NotFoundFailure()));
    }
    final value = ref.watch(testDetailProvider(testId));
    return value.when(
      loading: () =>
          Scaffold(appBar: AppBar(), body: const LoadingView(lines: 3)),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          error: e,
          onRetry: () => ref.invalidate(testDetailProvider(testId)),
        ),
      ),
      data: (test) => AppPage(
        title: test.title,
        subtitle: test.competenceName,
        bottomBar: BottomActionBar(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_erreur != null) ...[
                FormErrorBanner(error: _erreur!),
                const SizedBox(height: AppSpace.sm),
              ],
              AppButton(
                label: test.lastResult == null
                    ? 'Commencer le test'
                    : 'Repasser le test',
                icon: AppIcons.arrowRight,
                isLoading: _demarrage,
                onPressed: () => _commencer(testId),
              ),
            ],
          ),
        ),
        slivers: [
          SliverBody(
            children: [
              if (test.description.isNotEmpty)
                Text(
                  test.description,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              _Chiffres(test: test),
              const _Regles(),
              if (test.lastResult != null)
                InfoBanner(
                  tone: test.lastResult!.passed
                      ? InfoTone.success
                      : InfoTone.accent,
                  icon: test.lastResult!.passed
                      ? Icons.task_alt_rounded
                      : Icons.history_rounded,
                  message:
                      'Dernier passage : ${test.lastResult!.score.toStringAsFixed(0)} %'
                      '${test.lastResult!.passed ? ' — réussi.' : ' — il faut 60 % pour réussir.'}',
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Chiffres extends StatelessWidget {
  const _Chiffres({required this.test});
  final TestNumerique test;
  @override
  Widget build(BuildContext context) {
    Widget bloc(IconData icon, String valeur, String libelle) => Expanded(
      child: AppCard(
        padding: const EdgeInsets.all(AppSpace.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.green, size: AppIconSize.md),
            const SizedBox(height: AppSpace.xs),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                valeur,
                maxLines: 1,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            Text(
              libelle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          bloc(AppIcons.clock, '${test.durationMinutes ?? 15} min', 'Durée'),
          const SizedBox(width: AppSpace.sm),
          bloc(
            Icons.help_outline_rounded,
            test.questionCount > 0 ? '${test.questionCount}' : '—',
            'Questions',
          ),
          const SizedBox(width: AppSpace.sm),
          bloc(Icons.emoji_events_outlined, '60 %', 'À atteindre'),
        ],
      ),
    );
  }
}

class _Regles extends StatelessWidget {
  const _Regles();
  static const _regles = <(IconData, String)>[
    (Icons.shuffle_rounded, 'Les questions sont tirées au hasard pour vous.'),
    (
      Icons.checklist_rounded,
      'Plusieurs réponses peuvent être justes : cochez toutes les bonnes.',
    ),
    (
      Icons.timer_outlined,
      'Le chronomètre démarre dès que vous commencez ; à la fin du temps, vos réponses sont envoyées.',
    ),
    (Icons.wifi_rounded, 'Restez connecté jusqu’à l’envoi de vos réponses.'),
  ];
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Avant de commencer', style: text.titleMedium),
          const SizedBox(height: AppSpace.sm),
          for (final r in _regles)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.xxs + 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.greenSoft,
                      borderRadius: BorderRadius.circular(AppRadius.badge),
                    ),
                    child: Icon(r.$1, size: 16, color: AppColors.green),
                  ),
                  const SizedBox(width: AppSpace.sm),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(r.$2, style: text.bodyMedium),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
