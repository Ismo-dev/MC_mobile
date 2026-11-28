import 'package:flutter/material.dart';
import 'package:mlc_mobile/core/widgets/app_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/utils/date_format.dart';
import 'package:mlc_mobile/core/widgets/app_card.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/paginated_list_view.dart';
import 'package:mlc_mobile/features/portfolio/domain/portfolio_models.dart';
import 'package:mlc_mobile/features/portfolio/presentation/portfolio_media_preview.dart';
import 'package:mlc_mobile/features/portfolio/presentation/portfolio_providers.dart';

/// Portfolio : chaque réalisation en grande vignette (photo, ou pictogramme du type de média), titre et date.
class PortfolioListScreen extends ConsumerWidget {
  const PortfolioListScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(
      actions: [
        RoundIconButton(
          tooltip: 'Ajouter une réalisation',
          icon: AppIcons.add,
          onPressed: () => context.push('/portfolio/nouvelle'),
        ),
        const SizedBox(width: AppSpace.sm),
      ],
    ),
    body: PaginatedListView<PortfolioRealisation>(
      header: const PageHeading(
        title: 'Mon portfolio',
        subtitle: 'Montrez votre travail en photos, vidéos ou documents.',
      ),
      key: ValueKey(ref.watch(portfolioRevisionProvider)),
      pageSize: 20,
      emptyIcon: AppIcons.portfolio,
      emptyTitle: 'Aucune réalisation',
      emptyMessage: 'Votre portfolio est facultatif. Ajoutez une réalisation quand vous souhaitez présenter votre travail.',
      emptyActionLabel: 'Ajouter une réalisation',
      onEmptyAction: () => context.push('/portfolio/nouvelle'),
      fetchPage: (page, size) =>
          ref.read(portfolioRepositoryProvider).list(page: page, size: size),
      itemBuilder: (context, item) => _Vignette(
        item: item,
        onTap: () => context.push('/portfolio/${item.id}'),
      ),
    ),
  );
}

class _Vignette extends StatelessWidget {
  const _Vignette({required this.item, required this.onTap});
  final PortfolioRealisation item;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final image = item.media
        .where((e) => e.type == PortfolioMediaType.image)
        .firstOrNull;
    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      semanticLabel: item.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: image != null ? 16 / 9 : 3,
            child: image != null
                ? PortfolioMediaPreview(
                    url: image.url,
                    localBytes: image.localBytes,
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                    cacheWidth: 720,
                  )
                : _MediaIcon(
                    type: item.media.isEmpty ? null : item.media.first.type,
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.md,
              AppSpace.sm,
              AppSpace.md,
              AppSpace.md,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: text.titleMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        [
                          if (item.date != null) formatDateFr(item.date!),
                          item.media.isEmpty
                              ? 'Sans média'
                              : '${item.media.length} média${item.media.length > 1 ? 's' : ''}',
                        ].join(' · '),
                        style: text.bodySmall?.copyWith(color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                const Icon(AppIcons.chevron, color: AppColors.muted),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MediaIcon extends StatelessWidget {
  const _MediaIcon({this.type});
  final PortfolioMediaType? type;
  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.mist,
    child: Center(
      child: Icon(
        type == PortfolioMediaType.video
            ? AppIcons.video
            : type == PortfolioMediaType.document
            ? AppIcons.document
            : AppIcons.portfolio,
        color: AppColors.muted,
        size: 36,
      ),
    ),
  );
}
