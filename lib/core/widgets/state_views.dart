import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/widgets/app_button.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';

/// Chargement : silhouettes de cartes (le contenu à venir se devine) ; [compact] = simple indicateur.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.compact = false, this.lines = 4});
  final bool compact;
  final int lines;
  @override
  Widget build(BuildContext context) => compact
      ? const Center(child: CircularProgressIndicator())
      : Semantics(
          label: 'Chargement en cours',
          child: ListView.separated(
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            itemCount: lines,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, i) => const SkeletonCard(),
          ),
        );
}

/// Bloc gris qui « respire » doucement pendant un chargement.
class SkeletonBox extends StatefulWidget {
  const SkeletonBox({super.key, this.width, this.height = 14, this.radius = 8});
  final double? width;
  final double height;
  final double radius;
  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    Widget box(double t) => Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: Color.lerp(AppColors.border, AppColors.surface, t),
        borderRadius: BorderRadius.circular(widget.radius),
      ),
    );
    return ExcludeSemantics(
      child: still
          ? box(0)
          : AnimatedBuilder(animation: _c, builder: (_, _) => box(_c.value)),
    );
  }
}

/// Silhouette d'une carte de liste (pastille + deux lignes).
class SkeletonCard extends StatelessWidget {
  const SkeletonCard({super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.border),
    ),
    child: const Row(
      children: [
        SkeletonBox(width: 44, height: 44, radius: 22),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox(width: 160),
              SizedBox(height: 8),
              SkeletonBox(width: 100, height: 12),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Aucune donnée : un titre, une explication et, si possible, l'action qui remplit l'écran.
class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.message,
    this.icon = AppIcons.empty,
    this.actionLabel,
    this.onAction,
    this.title,
  });
  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? title;

  @override
  Widget build(BuildContext context) => _Centered(
    icon: icon,
    color: AppColors.green,
    background: AppColors.greenSoft,
    title: title,
    message: message,
    actionLabel: actionLabel,
    onAction: onAction,
    primaryAction: true,
  );
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, this.onRetry});
  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final icon = switch (error) {
      NetworkFailure() => AppIcons.offline,
      ForbiddenFailure() => AppIcons.forbidden,
      NotFoundFailure() => AppIcons.notFound,
      _ => AppIcons.error,
    };
    return _Centered(
      icon: icon,
      color: AppColors.error,
      background: AppColors.errorSoft,
      message: failureMessage(error),
      actionLabel: onRetry == null ? null : 'Réessayer',
      onAction: onRetry,
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({
    required this.icon,
    required this.color,
    required this.background,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.title,
    this.primaryAction = false,
  });
  final IconData icon;
  final Color color;
  final Color background;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? title;
  final bool primaryAction;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: background,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 38, color: color),
          ),
          const SizedBox(height: 20),
          if (title != null) ...[
            Text(
              title!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
          ],
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.muted),
            ),
          ),
          if (onAction != null) ...[
            const SizedBox(height: 20),
            AppButton(
              label: actionLabel!,
              onPressed: onAction,
              expand: false,
              variant: primaryAction
                  ? AppButtonVariant.primary
                  : AppButtonVariant.secondary,
            ),
          ],
        ],
      ),
    ),
  );
}

/// Gère loading / error / empty / data d'un AsyncValue en un seul widget.
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    super.key,
    required this.value,
    required this.data,
    required this.onRetry,
    this.isEmpty,
    this.emptyMessage = 'Rien à afficher pour le moment.',
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback onRetry;
  final bool Function(T data)? isEmpty;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) => value.when(
    loading: () => const LoadingView(),
    error: (e, _) => ErrorView(error: e, onRetry: onRetry),
    data: (d) => (isEmpty?.call(d) ?? false)
        ? EmptyView(message: emptyMessage)
        : data(d),
  );
}
