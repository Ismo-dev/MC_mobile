import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_theme.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/widgets/app_banner.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/features/tests/domain/test_numerique_models.dart';
import 'package:mlc_mobile/features/tests/presentation/test_numerique_providers.dart';

/// Passage chronométré : une question à la fois, chronomètre visible, envoi automatique à l'échéance.
class TestQuestionScreen extends ConsumerStatefulWidget {
  const TestQuestionScreen({super.key, this.id});
  final String? id;
  @override
  ConsumerState<TestQuestionScreen> createState() => _TestQuestionScreenState();
}

class _TestQuestionScreenState extends ConsumerState<TestQuestionScreen> {
  Timer? _tic;
  Duration _restant = Duration.zero;
  bool _envoi = false;
  bool _alerteAnnoncee = false;
  Object? _erreur;

  String get _id => widget.id ?? '';

  @override
  void initState() {
    super.initState();
    _tic = Timer.periodic(const Duration(seconds: 1), (_) => _tictac());
    WidgetsBinding.instance.addPostFrameCallback((_) => _tictac());
  }

  @override
  void dispose() {
    _tic?.cancel();
    super.dispose();
  }

  void _tictac() {
    final run = ref.read(testRunProvider(_id));
    if (run == null || !mounted) return;
    final r = run.session.restant();
    setState(() => _restant = r);
    if (!_alerteAnnoncee &&
        r <= const Duration(minutes: 1) &&
        r > Duration.zero) {
      _alerteAnnoncee = true;
      SemanticsService.sendAnnouncement(
        View.of(context),
        'Plus qu’une minute.',
        TextDirection.ltr,
      );
    }
    // Échéance atteinte : les réponses déjà données sont envoyées.
    if (r == Duration.zero && !_envoi) _envoyer();
  }

  void _repondre(TestRun run, TestQuestion q, TestAnswer a) {
    ref.read(testRunProvider(_id).notifier).state = run.copyWith(
      answers: {...run.answers, q.id: a},
    );
  }

  void _aller(TestRun run, int index) =>
      ref.read(testRunProvider(_id).notifier).state = run.copyWith(
        index: index,
      );

  Future<void> _terminer(TestRun run) async {
    final manquantes = run.session.questions.length - run.repondues;
    if (manquantes > 0) {
      final ok = await showModalBottomSheet<bool>(
        context: context,
        builder: (ctx) => _ConfirmerEnvoi(manquantes: manquantes),
      );
      if (ok != true) return;
    }
    await _envoyer();
  }

  Future<void> _envoyer() async {
    final run = ref.read(testRunProvider(_id));
    if (run == null || _envoi) return;
    setState(() {
      _envoi = true;
      _erreur = null;
    });
    try {
      final result = await ref
          .read(testNumeriqueRepositoryProvider)
          .submitSession(run.session, TestAnswers(run.answers));
      ref.read(testsRevisionProvider.notifier).state++;
      _tic?.cancel();
      if (!mounted) return;
      ref.read(testRunProvider(_id).notifier).state = null;
      context.go('/tests/$_id/resultat', extra: result);
    } on AppFailure catch (e) {
      if (mounted) setState(() => _erreur = e);
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  Future<bool> _confirmerQuitter() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Quitter le test ?'),
        content: const Text(
          'Le chronomètre continue. Si vous ne revenez pas avant la fin du temps, vos réponses ne seront pas envoyées.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Continuer le test'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Quitter'),
          ),
        ],
      ),
    );
    return ok == true;
  }

  @override
  Widget build(BuildContext context) {
    final run = ref.watch(testRunProvider(_id));
    if (run == null) {
      // Application relancée ou lien direct : la session n'est plus en mémoire.
      return Scaffold(
        appBar: AppBar(title: const Text('Test')),
        body: EmptyView(
          icon: AppIcons.tests,
          title: 'Passage interrompu',
          message: 'Revenez à la présentation du test pour le reprendre.',
          actionLabel: 'Revenir au test',
          onAction: () => context.go('/tests/$_id'),
        ),
      );
    }
    final questions = run.session.questions;
    if (questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyView(message: 'Ce test ne contient aucune question.'),
      );
    }
    final index = run.index.clamp(0, questions.length - 1);
    final q = questions[index];
    final derniere = index == questions.length - 1;
    final text = Theme.of(context).textTheme;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmerQuitter() && context.mounted) context.go('/tests');
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Quitter le test',
            icon: const Icon(AppIcons.close),
            onPressed: () async {
              if (await _confirmerQuitter() && context.mounted) {
                context.go('/tests');
              }
            },
          ),
          title: Text(
            'Question ${index + 1} sur ${questions.length}',
            style: text.titleMedium,
          ),
          actions: [
            _Chrono(restant: _restant),
            const SizedBox(width: AppSpace.sm),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: (index + 1) / questions.length),
              duration: AppMotion.base,
              builder: (_, v, _) => LinearProgressIndicator(
                value: v,
                minHeight: 4,
                backgroundColor: AppColors.border,
                color: AppColors.gold,
              ),
            ),
          ),
        ),
        body: ListView(
          padding: EdgeInsets.fromLTRB(
            AppSpace.inset(context),
            AppSpace.lg,
            AppSpace.inset(context),
            AppSpace.lg,
          ),
          children: [
            AnimatedSwitcher(
              duration: AppMotion.base,
              transitionBuilder: (c, a) => FadeTransition(
                opacity: a,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(.03, 0),
                    end: Offset.zero,
                  ).animate(a),
                  child: c,
                ),
              ),
              child: KeyedSubtree(
                key: ValueKey(q.id),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(q.prompt, style: text.headlineSmall),
                    const SizedBox(height: AppSpace.xs),
                    Text(
                      switch (q.type) {
                        QuestionType.choixMultiple =>
                          'Cochez toutes les bonnes réponses.',
                        QuestionType.texteLibre => 'Répondez en quelques mots.',
                        _ => 'Choisissez une réponse.',
                      },
                      style: text.bodyMedium?.copyWith(color: AppColors.muted),
                    ),
                    const SizedBox(height: AppSpace.lg),
                    if (q.type == QuestionType.texteLibre)
                      TextFormField(
                        key: ValueKey('t-${q.id}'),
                        initialValue: run.answers[q.id]?.text ?? '',
                        maxLines: 4,
                        decoration: const InputDecoration(
                          hintText: 'Votre réponse',
                        ),
                        onChanged: (v) => _repondre(
                          ref.read(testRunProvider(_id))!,
                          q,
                          TestAnswer(text: v),
                        ),
                      )
                    else
                      for (final o in q.options) ...[
                        _Option(
                          label: o.label,
                          multiple: q.type == QuestionType.choixMultiple,
                          selected:
                              run.answers[q.id]?.optionIds.contains(o.id) ??
                              false,
                          onTap: _envoi
                              ? null
                              : () {
                                  final actuels =
                                      run.answers[q.id]?.optionIds ??
                                      const <String>[];
                                  final ids =
                                      q.type == QuestionType.choixMultiple
                                      ? (actuels.contains(o.id)
                                            ? (List<String>.of(actuels)
                                                ..remove(o.id))
                                            : <String>[...actuels, o.id])
                                      : [o.id];
                                  _repondre(run, q, TestAnswer(optionIds: ids));
                                },
                        ),
                        const SizedBox(height: AppSpace.sm),
                      ],
                  ],
                ),
              ),
            ),
            if (_erreur != null) ...[
              const SizedBox(height: AppSpace.sm),
              FormErrorBanner(error: _erreur!),
            ],
          ],
        ),
        bottomNavigationBar: BottomActionBar(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Pastilles(run: run, onTap: (i) => _aller(run, i)),
              const SizedBox(height: AppSpace.sm),
              Row(
                children: [
                  if (index > 0) ...[
                    Expanded(
                      child: AppButton(
                        label: 'Précédente',
                        variant: AppButtonVariant.secondary,
                        onPressed: _envoi ? null : () => _aller(run, index - 1),
                      ),
                    ),
                    const SizedBox(width: AppSpace.sm),
                  ],
                  Expanded(
                    flex: 2,
                    child: AppButton(
                      label: derniere ? 'Envoyer mes réponses' : 'Suivante',
                      icon: derniere ? AppIcons.check : AppIcons.arrowRight,
                      isLoading: _envoi,
                      onPressed: derniere
                          ? () => _terminer(run)
                          : () => _aller(run, index + 1),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Chronomètre : vert pâle, puis rouge pendant la dernière minute.
class _Chrono extends StatelessWidget {
  const _Chrono({required this.restant});
  final Duration restant;
  @override
  Widget build(BuildContext context) {
    final urgent = restant <= const Duration(minutes: 1);
    final mm = restant.inMinutes.toString().padLeft(2, '0');
    final ss = (restant.inSeconds % 60).toString().padLeft(2, '0');
    return Semantics(
      label:
          'Temps restant : ${restant.inMinutes} minutes ${restant.inSeconds % 60} secondes',
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: AppMotion.base,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.sm,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: urgent ? AppColors.errorSoft : AppColors.greenSoft,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.timer_outlined,
              size: 18,
              color: urgent ? AppColors.error : AppColors.green,
            ),
            const SizedBox(width: 4),
            Text(
              '$mm:$ss',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: urgent ? AppColors.error : AppColors.green,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Proposition de réponse : grande zone tactile, case (plusieurs réponses) ou rond (une réponse).
class _Option extends StatelessWidget {
  const _Option({
    required this.label,
    required this.multiple,
    required this.selected,
    this.onTap,
  });
  final String label;
  final bool multiple;
  final bool selected;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    checked: multiple ? selected : null,
    inMutuallyExclusiveGroup: !multiple,
    button: true,
    label: label,
    excludeSemantics: true,
    child: AnimatedContainer(
      duration: AppMotion.fast,
      decoration: BoxDecoration(
        color: selected ? AppColors.greenSoft : AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.field),
        border: Border.all(
          color: selected ? AppColors.green : AppColors.border,
          width: selected ? 1.8 : 1,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.field),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.md),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: AppMotion.fast,
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: selected ? AppColors.green : Colors.transparent,
                    shape: multiple ? BoxShape.rectangle : BoxShape.circle,
                    borderRadius: multiple ? BorderRadius.circular(6) : null,
                    border: Border.all(
                      color: selected ? AppColors.green : AppColors.muted,
                      width: 2,
                    ),
                  ),
                  child: selected
                      ? const Icon(
                          AppIcons.check,
                          size: 16,
                          color: Colors.white,
                        )
                      : null,
                ),
                const SizedBox(width: AppSpace.sm),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Une pastille par question : remplie si répondue, entourée pour la question affichée.
class _Pastilles extends StatelessWidget {
  const _Pastilles({required this.run, required this.onTap});
  final TestRun run;
  final ValueChanged<int> onTap;
  @override
  Widget build(BuildContext context) {
    final qs = run.session.questions;
    return SizedBox(
      height: 32,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: qs.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (_, i) {
          final repondue =
              run.answers[qs[i].id]?.optionIds.isNotEmpty == true ||
              (run.answers[qs[i].id]?.text.isNotEmpty ?? false);
          final active = i == run.index;
          return Semantics(
            button: true,
            label: 'Question ${i + 1}${repondue ? ', répondue' : ''}',
            excludeSemantics: true,
            child: InkWell(
              onTap: () => onTap(i),
              customBorder: const CircleBorder(),
              child: Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: repondue ? AppColors.green : AppColors.surface,
                  border: Border.all(
                    color: active
                        ? AppColors.gold
                        : (repondue ? AppColors.green : AppColors.border),
                    width: active ? 2.4 : 1,
                  ),
                ),
                child: Text(
                  '${i + 1}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: repondue ? Colors.white : AppColors.anthracite,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ConfirmerEnvoi extends StatelessWidget {
  const _ConfirmerEnvoi({required this.manquantes});
  final int manquantes;
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.gutter,
          0,
          AppSpace.gutter,
          AppSpace.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.goldSoft,
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              child: const Icon(
                Icons.help_outline_rounded,
                color: AppColors.goldDeep,
              ),
            ),
            const SizedBox(height: AppSpace.md),
            Text('Envoyer maintenant ?', style: text.titleLarge),
            const SizedBox(height: AppSpace.xs),
            Text(
              '$manquantes question${manquantes > 1 ? 's sont restées' : ' est restée'} sans réponse. '
              'Une question sans réponse compte comme fausse.',
              style: text.bodyMedium?.copyWith(color: AppColors.muted),
            ),
            const SizedBox(height: AppSpace.lg),
            AppButton(
              label: 'Envoyer mes réponses',
              onPressed: () => Navigator.pop(context, true),
            ),
            const SizedBox(height: AppSpace.xs),
            AppButton(
              label: 'Revoir mes réponses',
              variant: AppButtonVariant.ghost,
              onPressed: () => Navigator.pop(context, false),
            ),
          ],
        ),
      ),
    );
  }
}
