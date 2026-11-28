import 'package:flutter/material.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';
import 'package:mlc_mobile/core/widgets/reveal.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/widgets/state_views.dart';

/// Liste paginée générique (low-data : une page à la fois, chargement au scroll).
/// Gère : chargement initial, vide, erreur (+ réessayer), chargement de la page suivante,
/// erreur sur page suivante, pull-to-refresh.
///
/// Pour relancer la liste quand des filtres changent, donner une nouvelle `key`
/// (ex. `ValueKey(filters)`) : l'état est alors réinitialisé.
class PaginatedListView<T> extends StatefulWidget {
  const PaginatedListView({
    super.key,
    required this.fetchPage,
    required this.itemBuilder,
    this.pageSize = 20,
    this.emptyMessage = 'Rien à afficher pour le moment.',
    this.padding,
    this.header,
    this.emptyTitle,
    this.emptyIcon,
    this.emptyActionLabel,
    this.onEmptyAction,
  });

  /// Retourne les éléments de la page demandée (0-based). Moins de [pageSize] éléments = dernière page.
  final Future<List<T>> Function(int page, int size) fetchPage;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final int pageSize;
  final String emptyMessage;

  /// null = marges de la charte, centrées sur tablette.
  final EdgeInsetsGeometry? padding;

  /// Contenu affiché au-dessus de la liste (introduction, filtres) ; il défile avec elle.
  final Widget? header;
  final String? emptyTitle;
  final IconData? emptyIcon;
  final String? emptyActionLabel;
  final VoidCallback? onEmptyAction;

  @override
  State<PaginatedListView<T>> createState() => _PaginatedListViewState<T>();
}

class _PaginatedListViewState<T> extends State<PaginatedListView<T>> {
  final _items = <T>[];
  final _controller = ScrollController();
  int _nextPage = 0;
  bool _loading = false;
  bool _hasMore = true;
  bool _started = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_controller.hasClients &&
        _controller.position.extentAfter < 300 &&
        _hasMore &&
        !_loading &&
        _error == null) {
      _load();
    }
  }

  Future<void> _load({bool reset = false}) async {
    if (_loading) return;
    final page = reset ? 0 : _nextPage;
    setState(() {
      _loading = true;
      _started = true;
      _error = null;
    });
    try {
      final data = await widget.fetchPage(page, widget.pageSize);
      if (!mounted) return;
      setState(() {
        if (reset) _items.clear();
        _items.addAll(data);
        _hasMore = data.length >= widget.pageSize;
        _nextPage = page + 1;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final padding =
        widget.padding ??
        EdgeInsets.fromLTRB(
          AppSpace.inset(context),
          AppSpace.md,
          AppSpace.inset(context),
          AppSpace.xxl,
        );
    if (_items.isEmpty) {
      final Widget etat;
      if (_loading || !_started) {
        etat = const SkeletonCard();
      } else if (_error != null) {
        etat = ErrorView(error: _error!, onRetry: () => _load(reset: true));
      } else {
        etat = EmptyView(
          title: widget.emptyTitle,
          message: widget.emptyMessage,
          icon: widget.emptyIcon ?? AppIcons.empty,
          actionLabel: widget.emptyActionLabel,
          onAction: widget.onEmptyAction,
        );
      }
      if (widget.header == null && etat is! SkeletonCard) return etat;
      return ListView(
        padding: padding,
        children: [
          if (widget.header != null) ...[
            widget.header!,
            const SizedBox(height: AppSpace.md),
          ],
          if (etat is SkeletonCard) ...[
            for (var i = 0; i < 4; i++) ...[
              if (i > 0) const SizedBox(height: AppSpace.sm),
              const SkeletonCard(),
            ],
          ] else
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.xl),
              child: etat,
            ),
        ],
      );
    }
    final hasFooter = _loading || _error != null;
    final offset = widget.header == null ? 0 : 1;
    return RefreshIndicator(
      color: AppColors.green,
      onRefresh: () => _load(reset: true),
      child: ListView.separated(
        controller: _controller,
        padding: padding,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: _items.length + offset + (hasFooter ? 1 : 0),
        separatorBuilder: (_, i) =>
            SizedBox(height: i == 0 && offset == 1 ? AppSpace.md : AppSpace.sm),
        itemBuilder: (context, j) {
          if (offset == 1 && j == 0) return widget.header!;
          final i = j - offset;
          if (i < _items.length) {
            return Reveal(
              index: i,
              child: widget.itemBuilder(context, _items[i]),
            );
          }
          if (_error != null) {
            return Column(
              children: [
                Text(failureMessage(_error!), textAlign: TextAlign.center),
                TextButton(onPressed: _load, child: const Text('Réessayer')),
              ],
            );
          }
          return const Padding(
            padding: EdgeInsets.all(8),
            child: Center(child: CircularProgressIndicator()),
          );
        },
      ),
    );
  }
}
