import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mlc_mobile/app/theme/app_tokens.dart';
import 'package:mlc_mobile/core/errors/app_failure.dart';
import 'package:mlc_mobile/core/widgets/choice_sheet_field.dart';
import 'package:mlc_mobile/features/passport/domain/passport_models.dart';
import 'package:mlc_mobile/features/passport/presentation/passport_providers.dart';

/// Choix d'une région puis d'une commune (la commune dépend de la région).
/// [regionLabel] et [communeLabel] précisent si le choix est facultatif.
class RegionCommuneFields extends ConsumerWidget {
  const RegionCommuneFields({
    super.key,
    required this.regionId,
    required this.communeId,
    required this.onRegion,
    required this.onCommune,
    this.regionLabel = 'Région',
    this.communeLabel = 'Commune',
    this.communeError,
    this.enabled = true,
  });

  final String? regionId;
  final String? communeId;
  final ValueChanged<Region> onRegion;
  final ValueChanged<Commune> onCommune;
  final String regionLabel;
  final String communeLabel;
  final String? communeError;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final regions = ref.watch(regionsProvider);
    final communes = regionId == null
        ? null
        : ref.watch(communesProvider(regionId!));
    final region = regions.asData?.value
        .where((r) => r.id == regionId)
        .firstOrNull;
    final commune = communes?.asData?.value
        .where((c) => c.id == communeId)
        .firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChoiceSheetField<Region>(
          label: regionLabel,
          options: regions.asData?.value ?? const [],
          labelOf: (r) => r.nom,
          selected: region,
          enabled: enabled,
          isLoading: regions.isLoading,
          errorText: regions.hasError ? failureMessage(regions.error!) : null,
          onChanged: onRegion,
        ),
        const SizedBox(height: AppSpace.md),
        ChoiceSheetField<Commune>(
          label: communeLabel,
          placeholder: regionId == null
              ? 'Choisissez d’abord une région'
              : 'Choisir',
          enabled: enabled && regionId != null,
          options: communes?.asData?.value ?? const [],
          labelOf: (c) => c.nom,
          selected: commune,
          isLoading: communes?.isLoading ?? false,
          errorText:
              communeError ??
              (communes?.hasError == true
                  ? failureMessage(communes!.error!)
                  : null),
          onChanged: onCommune,
        ),
      ],
    );
  }
}
