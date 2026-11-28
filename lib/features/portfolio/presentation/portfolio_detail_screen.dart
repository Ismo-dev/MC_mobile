import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/utils/date_format.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/app/theme/app_theme.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/utils/snackbars.dart';
import 'package:mlc_mobile/core/widgets/app_list_tile.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:mlc_mobile/core/widgets/facts_card.dart';
import 'package:mlc_mobile/core/widgets/section_header.dart';
import 'package:mlc_mobile/core/widgets/app_dialogs.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';
import 'package:mlc_mobile/features/portfolio/domain/portfolio_models.dart';
import 'package:mlc_mobile/features/portfolio/presentation/portfolio_media_preview.dart';
import 'package:mlc_mobile/features/portfolio/presentation/portfolio_providers.dart';

/// Fiche d'une réalisation : médias en grand, titre, date, description et lien.
class PortfolioDetailScreen extends ConsumerWidget {
  const PortfolioDetailScreen({super.key, this.id});
  final String? id;

  Future<void> _supprimer(
    BuildContext context,
    WidgetRef ref,
    PortfolioRealisation item,
  ) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Supprimer cette réalisation ?',
      message: 'Cette action supprime la réalisation de votre portfolio.',
      confirmLabel: 'Supprimer',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    try {
      await ref.read(portfolioRepositoryProvider).delete(item.id);
      ref.read(portfolioRevisionProvider.notifier).state++;
      if (context.mounted) context.go('/portfolio');
    } catch (e) {
      if (context.mounted) showError(context, failureMessage(e));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemId = id;
    if (itemId == null || itemId.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: const ErrorView(error: NotFoundFailure()),
      );
    }
    final value = ref.watch(portfolioDetailProvider(itemId));
    return value.when(
      loading: () =>
          Scaffold(appBar: AppBar(), body: const LoadingView(lines: 4)),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          error: e,
          onRetry: () => ref.invalidate(portfolioDetailProvider(itemId)),
        ),
      ),
      data: (item) {
        final text = Theme.of(context).textTheme;
        return AppPage(
          eyebrow: 'Réalisation',
          title: item.title,
          subtitle: item.date == null ? null : formatDateFr(item.date!),
          actions: [
            MenuSuppression(
              label: 'Supprimer',
              onSelected: () => _supprimer(context, ref, item),
            ),
          ],
          bottomBar: BottomActionBar(
            child: AppButton(
              label: 'Modifier',
              icon: AppIcons.edit,
              onPressed: () => context.push('/portfolio/${item.id}/modifier'),
            ),
          ),
          slivers: [
            SliverBody(
              spacing: AppSpace.lg,
              children: [
                if (item.media.isEmpty)
                  Container(
                    height: 160,
                    decoration: BoxDecoration(
                      color: AppColors.mist,
                      borderRadius: BorderRadius.circular(AppRadius.card),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          AppIcons.portfolio,
                          color: AppColors.muted,
                          size: 32,
                        ),
                        const SizedBox(height: AppSpace.xs),
                        Text(
                          'Aucun média joint',
                          style: text.bodyMedium?.copyWith(
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Column(
                    children: [
                      for (final media in item.media)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpace.sm),
                          child: _Media(media: media),
                        ),
                    ],
                  ),
                if (item.description.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(title: 'Description'),
                      Text(item.description, style: text.bodyLarge),
                    ],
                  ),
                if (item.linkUrl != null && item.linkUrl!.isNotEmpty)
                  AppListGroup(
                    children: [
                      AppListTile(
                        icon: Icons.link_rounded,
                        title: 'Lien',
                        subtitle: item.linkUrl,
                      ),
                    ],
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _Media extends StatelessWidget {
  const _Media({required this.media});
  final PortfolioMedia media;
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (media.type == PortfolioMediaType.image)
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.card),
            child: PortfolioMediaPreview(
              url: media.url,
              localBytes: media.localBytes,
              height: 220,
              width: double.infinity,
              fit: BoxFit.cover,
              cacheWidth: 720,
            ),
          )
        else
          AppListGroup(
            children: [
              AppListTile(
                icon: media.type == PortfolioMediaType.video
                    ? AppIcons.video
                    : AppIcons.document,
                title: media.fileName ?? media.type.label,
                subtitle: media.type.label,
              ),
            ],
          ),
        if (media.caption != null) ...[
          const SizedBox(height: AppSpace.xxs),
          Text(
            media.caption!,
            style: text.bodySmall?.copyWith(color: AppColors.muted),
          ),
        ],
      ],
    );
  }
}
