import 'package:flutter/material.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/app_switch_tile.dart';
import 'package:mlc_mobile/core/widgets/app_text_field.dart';
import 'package:mlc_mobile/core/widgets/choice_sheet_field.dart';
import 'package:mlc_mobile/core/widgets/field_label.dart';
import 'package:mlc_mobile/core/widgets/form_scaffold.dart';
import 'package:mlc_mobile/core/widgets/section_header.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:mlc_mobile/core/widgets/reveal.dart';
import 'package:mlc_mobile/core/widgets/status_badge.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/utils/snackbars.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/features/admin/domain/admin_models.dart';
import 'package:mlc_mobile/features/admin/presentation/admin_providers.dart';

class AdminTestsScreen extends ConsumerWidget {
  const AdminTestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(adminTestsProvider);
    final text = Theme.of(context).textTheme;
    return AppPage(
      eyebrow: 'Administration',
      title: 'Tests numériques',
      subtitle: 'Banque de QCM par compétence',
      onRefresh: () => ref.refresh(adminTestsProvider.future),
      slivers: [
        ...items.when(
          loading: () => [const SliverToBoxAdapter(child: SkeletonCard())],
          error: (error, _) => [
            SliverToBoxAdapter(
              child: ErrorView(
                error: error,
                onRetry: () => ref.invalidate(adminTestsProvider),
              ),
            ),
          ],
          data: (list) => list.isEmpty
              ? [
                  const SliverToBoxAdapter(
                    child: EmptyView(message: 'Aucun test numérique.'),
                  ),
                ]
              : [
                  SliverList.separated(
                    itemCount: list.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpace.sm),
                    itemBuilder: (context, index) {
                      final test = list[index];
                      return Reveal(
                        index: index,
                        child: AppCard(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: AppColors.mist,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.quiz_outlined,
                                  color: AppColors.green,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: AppSpace.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      test.title,
                                      style: text.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${test.questions.length} questions',
                                      style: text.bodySmall?.copyWith(
                                        color: AppColors.muted,
                                      ),
                                    ),
                                    if (test.description.isNotEmpty) ...[
                                      const SizedBox(height: AppSpace.xxs),
                                      Text(
                                        test.description,
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                        style: text.bodyMedium,
                                      ),
                                    ],
                                    const SizedBox(height: AppSpace.xs),
                                    StatusBadge(
                                      label: test.status == 'PUBLIQUE'
                                          ? 'Publié'
                                          : 'Brouillon',
                                      tone: test.status == 'PUBLIQUE'
                                          ? BadgeTone.success
                                          : BadgeTone.neutral,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
        ),
      ],
    );
  }
}

class AdminTestEditorScreen extends ConsumerStatefulWidget {
  const AdminTestEditorScreen({super.key, this.test});

  final AdminQcmTest? test;

  @override
  ConsumerState<AdminTestEditorScreen> createState() =>
      _AdminTestEditorScreenState();
}

class _AdminTestEditorScreenState extends ConsumerState<AdminTestEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.test?.title ?? '');
  late final _description = TextEditingController(
    text: widget.test?.description ?? '',
  );
  late final List<_QuestionDraft> _questions = widget.test == null
      ? [_QuestionDraft()]
      : widget.test!.questions.map(_QuestionDraft.fromQuestion).toList();
  String? _competenceId;
  bool _active = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _competenceId = widget.test?.competenceId;
    _active = widget.test?.status == 'PUBLIQUE' || widget.test == null;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    for (final question in _questions) {
      question.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_competenceId == null || _competenceId!.isEmpty) {
      showError(context, 'Sélectionnez une compétence.');
      return;
    }
    for (var i = 0; i < _questions.length; i++) {
      final question = _questions[i];
      if (question.answers.length < 2 ||
          question.answers.every((answer) => !answer.correct)) {
        showError(
          context,
          'La question ${i + 1} doit avoir au moins deux réponses et une réponse correcte.',
        );
        return;
      }
      if (question.answers.any((answer) => answer.text.text.trim().isEmpty)) {
        showError(context, 'Toutes les propositions doivent être renseignées.');
        return;
      }
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(apiAdminRepositoryProvider)
          .saveTest(
            id: widget.test?.id,
            competenceId: _competenceId!,
            title: _title.text,
            description: _description.text,
            active: _active,
            questions: [
              for (var i = 0; i < _questions.length; i++)
                AdminQcmQuestion(
                  text: _questions[i].text.text,
                  order: i + 1,
                  answers: [
                    for (final answer in _questions[i].answers)
                      AdminQcmAnswer(
                        text: answer.text.text,
                        correct: answer.correct,
                      ),
                  ],
                ),
            ],
          );
      ref.invalidate(adminTestsProvider);
      ref.invalidate(adminDashboardProvider);
      if (mounted) {
        showSuccess(context, 'Test enregistré');
        context.pop();
      }
    } catch (error) {
      if (mounted) showError(context, failureMessage(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final competences = ref.watch(adminCompetencesProvider);
    final options = competences.value ?? const <AdminCompetence>[];
    final choisie = options.where((c) => c.id == _competenceId).firstOrNull;
    final text = Theme.of(context).textTheme;
    return FormScaffold(
      title: widget.test == null ? 'Créer un test' : 'Modifier le test',
      subtitle: 'QCM en ligne lié à une compétence',
      formKey: _formKey,
      submitLabel: 'Enregistrer le test',
      isLoading: _saving,
      onSubmit: _save,
      children: [
        ChoiceSheetField<AdminCompetence>(
          label: 'Compétence',
          options: options,
          labelOf: (c) => c.name,
          selected: choisie,
          isLoading: competences.isLoading,
          enabled: !_saving,
          errorText: competences.hasError
              ? 'Liste indisponible. Réessayez plus tard.'
              : null,
          onChanged: (c) => setState(() => _competenceId = c.id),
        ),
        AppTextField(
          label: 'Titre',
          controller: _title,
          enabled: !_saving,
          textCapitalization: TextCapitalization.sentences,
          validator: (value) => value == null || value.trim().isEmpty
              ? 'Le titre est obligatoire.'
              : null,
        ),
        AppTextField(
          label: 'Description (facultatif)',
          controller: _description,
          enabled: !_saving,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
        ),
        AppSwitchTile(
          title: 'Publier immédiatement',
          subtitle: 'Les citoyens le voient dans « Tests en ligne ».',
          value: _active,
          onChanged: _saving
              ? null
              : (value) => setState(() => _active = value),
        ),
        SectionHeader(
          title: 'Questions (${_questions.length})',
          actionLabel: 'Ajouter',
          onAction: _saving
              ? null
              : () => setState(() => _questions.add(_QuestionDraft())),
        ),
        Text(
          'Cochez les bonnes réponses : une question peut en avoir plusieurs.',
          style: text.bodySmall?.copyWith(color: AppColors.muted),
        ),
        for (var i = 0; i < _questions.length; i++) _questionCard(i),
      ],
    );
  }

  Widget _questionCard(int index) {
    final question = _questions[index];
    final text = Theme.of(context).textTheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.greenSoft,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${index + 1}',
                  style: text.labelLarge?.copyWith(color: AppColors.green),
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: Text('Question ${index + 1}', style: text.titleSmall),
              ),
              if (_questions.length > 1)
                RoundIconButton(
                  icon: AppIcons.delete,
                  tooltip: 'Supprimer la question',
                  onPressed: _saving
                      ? null
                      : () => setState(
                          () => _questions.removeAt(index).dispose(),
                        ),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          AppTextField(
            label: 'Énoncé',
            controller: question.text,
            enabled: !_saving,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Saisissez l’énoncé.'
                : null,
          ),
          const SizedBox(height: AppSpace.sm),
          const FieldLabel('Propositions'),
          for (var i = 0; i < question.answers.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.xs),
              child: Row(
                children: [
                  Checkbox(
                    value: question.answers[i].correct,
                    onChanged: _saving
                        ? null
                        : (value) => setState(
                            () => question.answers[i].correct = value ?? false,
                          ),
                  ),
                  Expanded(
                    child: TextFormField(
                      controller: question.answers[i].text,
                      enabled: !_saving,
                      decoration: InputDecoration(
                        hintText: 'Proposition ${i + 1}',
                        isDense: true,
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Renseignez la proposition.'
                          : null,
                    ),
                  ),
                  if (question.answers.length > 2)
                    IconButton(
                      tooltip: 'Supprimer la proposition',
                      onPressed: _saving
                          ? null
                          : () => setState(
                              () => question.answers.removeAt(i).dispose(),
                            ),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.muted,
                      ),
                    ),
                ],
              ),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: AppButton(
              label: 'Ajouter une proposition',
              icon: Icons.add_rounded,
              variant: AppButtonVariant.ghost,
              dense: true,
              expand: false,
              onPressed: _saving
                  ? null
                  : () => setState(() => question.answers.add(_AnswerDraft())),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionDraft {
  _QuestionDraft()
    : text = TextEditingController(),
      answers = [_AnswerDraft(correct: true), _AnswerDraft()];

  _QuestionDraft.fromQuestion(AdminQcmQuestion question)
    : text = TextEditingController(text: question.text),
      answers = question.answers.map(_AnswerDraft.fromAnswer).toList();

  final TextEditingController text;
  final List<_AnswerDraft> answers;

  void dispose() {
    text.dispose();
    for (final answer in answers) {
      answer.dispose();
    }
  }
}

class _AnswerDraft {
  _AnswerDraft({String value = '', this.correct = false})
    : text = TextEditingController(text: value);

  _AnswerDraft.fromAnswer(AdminQcmAnswer answer)
    : text = TextEditingController(text: answer.text),
      correct = answer.correct;

  final TextEditingController text;
  bool correct;

  void dispose() => text.dispose();
}
