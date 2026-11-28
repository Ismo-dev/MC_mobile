import 'package:flutter/material.dart';
import 'package:mlc_mobile/core/widgets/pill_tab_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mlc_mobile/core/widgets/app_banner.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/paginated_list_view.dart';
import 'package:mlc_mobile/features/mise_en_relation/domain/mise_en_relation_models.dart';
import 'package:mlc_mobile/features/mise_en_relation/presentation/mise_en_relation_providers.dart';
import 'package:mlc_mobile/features/mise_en_relation/presentation/relation_widgets.dart';

class RelationsScreen extends StatelessWidget {
  const RelationsScreen({super.key});
  @override
  Widget build(BuildContext context) => const DefaultTabController(
    length: 2,
    child: Scaffold(
      appBar: _Barre(),
      body: TabBarView(
        children: [
          _RelationList(received: true),
          _RelationList(received: false),
        ],
      ),
    ),
  );
}

class _Barre extends StatelessWidget implements PreferredSizeWidget {
  const _Barre();
  @override
  Size get preferredSize => const Size.fromHeight(64 + 60);
  @override
  Widget build(BuildContext context) => const TitreBarre(
    title: 'Mises en relation',
    bottom: PillTabBar(tabs: ['Reçues', 'Envoyées']),
  );
}

class _RelationList extends ConsumerWidget {
  const _RelationList({required this.received});
  final bool received;
  @override
  Widget build(
    BuildContext context,
    WidgetRef ref,
  ) => PaginatedListView<MiseEnRelation>(
    key: ValueKey<String>('$received-${ref.watch(relationsRevisionProvider)}'),
    pageSize: 20,
    header: received
        ? const InfoBanner(
            icon: Icons.shield_outlined,
            message: 'Les organisations ne voient ni votre nom ni votre numéro tant que vous n’avez pas accepté leur demande.',
          )
        : null,
    emptyTitle: received ? 'Aucune demande reçue' : 'Aucune demande envoyée',
    emptyMessage: received
        ? 'Complétez votre passeport : les organisations contactent les profils complets et vérifiés.'
        : 'Les demandes que vous envoyez à des talents apparaîtront ici.',
    emptyIcon: AppIcons.relations,
    fetchPage: (page, size) {
      final repo = ref.read(miseEnRelationRepositoryProvider);
      return received
          ? repo.listReceived(page: page, size: size)
          : repo.listSent(page: page, size: size);
    },
    itemBuilder: (context, relation) => RelationTile(
      relation: relation,
      recue: received,
      onTap: () => context.push('/relations/${relation.id}'),
    ),
  );
}
