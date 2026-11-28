import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mlc_mobile/app/config/app_config.dart';
import 'package:mlc_mobile/app/theme/app_colors.dart';
import 'package:mlc_mobile/core/media/secure_image.dart';
import 'package:mlc_mobile/core/widgets/app_icons.dart';

/// Aperçu d'une image locale mockée, d'une URL publique ou d'un fichier API authentifié.
class PortfolioMediaPreview extends ConsumerStatefulWidget {
  const PortfolioMediaPreview({
    super.key,
    required this.url,
    this.localBytes,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.cacheWidth,
  });

  final String url;
  final Uint8List? localBytes;
  final double? width;
  final double? height;
  final BoxFit fit;
  final int? cacheWidth;

  @override
  ConsumerState<PortfolioMediaPreview> createState() =>
      _PortfolioMediaPreviewState();
}

class _PortfolioMediaPreviewState extends ConsumerState<PortfolioMediaPreview> {
  String? _apiPath(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null) return null;
    final base = Uri.tryParse(AppConfig.apiBaseUrl);
    if (uri.hasScheme) {
      if ((uri.scheme == 'http' || uri.scheme == 'https') &&
          base != null &&
          uri.origin == base.origin) {
        return uri.toString();
      }
      return null;
    }
    return uri.path.startsWith('/api/v1/portfolio-medias/')
        ? uri.toString()
        : null;
  }

  bool _isExternalHttpUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
      return false;
    }
    return _apiPath(value) == null;
  }

  Widget _placeholder() => SizedBox(
    width: widget.width,
    height: widget.height,
    child: Container(
      color: AppColors.greenSoft,
      alignment: Alignment.center,
      child: const Icon(AppIcons.portfolio, color: AppColors.green),
    ),
  );

  Widget _image(Uint8List bytes) => Image.memory(
    bytes,
    width: widget.width,
    height: widget.height,
    fit: widget.fit,
    cacheWidth: widget.cacheWidth,
    errorBuilder: (_, _, _) => _placeholder(),
  );

  @override
  Widget build(BuildContext context) {
    final localBytes = widget.localBytes;
    if (localBytes != null) return _image(localBytes);

    final path = _apiPath(widget.url);
    if (path != null) {
      // Fichier privé : chargé avec le jeton de connexion par le provider partagé des images protégées.
      return ref
          .watch(imageProtegeeProvider(path))
          .when(
            data: (bytes) => bytes == null ? _placeholder() : _image(bytes),
            error: (_, _) => _placeholder(),
            loading: () => SizedBox(
              width: widget.width,
              height: widget.height,
              child: const Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
    }

    if (_isExternalHttpUrl(widget.url)) {
      return Image.network(
        widget.url,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        cacheWidth: widget.cacheWidth,
        errorBuilder: (_, _, _) => _placeholder(),
      );
    }
    return _placeholder();
  }
}
