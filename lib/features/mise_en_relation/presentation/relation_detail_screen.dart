import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mlc_mobile/features/admin/presentation/admin_providers.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_banner.dart';
import 'package:mlc_mobile/core/widgets/app_list_tile.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:mlc_mobile/core/widgets/stamp_badge.dart';
import 'package:mlc_mobile/features/mise_en_relation/presentation/relation_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/utils/date_format.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/app_dialogs.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/features/mise_en_relation/domain/mise_en_relation_models.dart';
import 'package:mlc_mobile/features/mise_en_relation/presentation/mise_en_relation_providers.dart';

class RelationDetailScreen extends ConsumerWidget {
  const RelationDetailScreen({super.key, this.id});
  final String? id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final relationId = id;
    if (relationId == null || relationId.isEmpty) {
      return const Scaffold(body: ErrorView(error: NotFoundFailure()));
    }
    final value = ref.watch(relationDetailProvider(relationId));
    return value.when(
      loading: () =>
          Scaffold(appBar: AppBar(), body: const LoadingView(lines: 2)),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          error: e,
          onRetry: () => ref.invalidate(relationDetailProvider(relationId)),
        ),
      ),
      data: (item) {
        final text = Theme.of(context).textTheme;
        final accepted = item.status == RelationStatus.acceptee;
        final contact = accepted ? item.contact : null;
        // Le citoyen reçoit les demandes ; l'organisation les envoie.
        final recue = ref.watch(currentRoleProvider).value != 'ORGANISATION';
        final nom = interlocuteur(item, recue: recue);
        return AppPage(
          title: nom,
          subtitle: 'Demande du ${formatDateFr(item.requestedAt)}',
          bottomBar: item.status == RelationStatus.enAttente
              ? BottomActionBar(
                  child: Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: 'Refuser',
                          variant: AppButtonVariant.secondary,
                          onPressed: () =>
                              _respond(context, ref, relationId, false),
                        ),
                      ),
                      const SizedBox(width: AppSpace.sm),
                      Expanded(
                        child: AppButton(
                          label: 'Accepter',
                          icon: AppIcons.check,
                          onPressed: () =>
                              _respond(context, ref, relationId, true),
                        ),
                      ),
                    ],
                  ),
                )
              : null,
          slivers: [
            SliverBody(
              children: [
                StampBadge(
                  large: true,
                  label: item.status.label,
                  icon: relationIcon(item.status),
                  tone: relationTone(item.status),
                ),
                AppCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.format_quote_rounded,
                        color: AppColors.gold,
                        size: 28,
                      ),
                      const SizedBox(width: AppSpace.xs),
                      Expanded(
                        child: Text(item.message, style: text.bodyLarge),
                      ),
                    ],
                  ),
                ),
                if (item.status == RelationStatus.enAttente)
                  const InfoBanner(
                    tone: InfoTone.accent,
                    icon: Icons.shield_outlined,
                    message:
                        'Si vous acceptez, l’organisation verra votre nom, votre téléphone et votre e-mail. '
                        'Si vous refusez, elle ne saura rien de plus sur vous.',
                  ),
                if (accepted && contact != null && !contact.isEmpty)
                  AppListGroup(
                    title: 'Coordonnées',
                    children: [
                      if (contact.telephone?.isNotEmpty == true)
                        AppListTile(
                          icon: AppIcons.phone,
                          title: contact.telephone!,
                          subtitle: 'Toucher pour copier',
                          trailing: const Icon(
                            AppIcons.copy,
                            color: AppColors.muted,
                            size: 20,
                          ),
                          onTap: () => _copier(context, contact.telephone!),
                        ),
                      if (contact.email?.isNotEmpty == true)
                        AppListTile(
                          icon: AppIcons.email,
                          title: contact.email!,
                          subtitle: 'Toucher pour copier',
                          trailing: const Icon(
                            AppIcons.copy,
                            color: AppColors.muted,
                            size: 20,
                          ),
                          onTap: () => _copier(context, contact.email!),
                        ),
                    ],
                  )
                else if (accepted)
                  const InfoBanner(
                    message: 'Demande acceptée. Aucune coordonnée n’a été transmise.',
                  ),
                if (item.respondedAt != null)
                  Text(
                    'Réponse le ${formatDateFr(item.respondedAt!)}',
                    style: text.bodySmall?.copyWith(color: AppColors.muted),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }

  void _copier(BuildContext context, String valeur) {
    Clipboard.setData(ClipboardData(text: valeur));
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Copié.')));
  }

  Future<void> _respond(
    BuildContext context,
    WidgetRef ref,
    String id,
    bool accept,
  ) async {
    if (!accept) {
      final confirmed = await confirmDialog(
        context,
        title: 'Refuser cette demande ?',
        message: 'La demande sera refusée.',
        confirmLabel: 'Refuser',
        destructive: true,
      );
      if (!confirmed || !context.mounted) return;
    }
    try {
      await ref
          .read(miseEnRelationRepositoryProvider)
          .respond(id, accept: accept);
      ref.read(relationsRevisionProvider.notifier).state++;
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(accept ? 'Demande acceptée.' : 'Demande refusée.'),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failureMessage(e))));
      }
    }
  }
}
