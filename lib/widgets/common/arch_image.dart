import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_radius.dart';
import 'shimmer_loading.dart';

/// A photograph clipped to an arch — fully rounded across the top, flat at
/// the bottom — with a shimmer placeholder and a token-coloured fallback.
///
/// [imageUrl] is either a bundled asset path (`assets/…`) or a remote URL.
/// Artwork that ships in the bundle — the brand banner, above all — is read
/// straight from it: the first thing anyone sees must not be able to go
/// blank because a fetch stalled, and a cold start should not wait on a
/// multi-megabyte download before the hero can paint.
class ArchImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Alignment alignment;
  final BorderRadius borderRadius;
  final IconData? errorIcon;
  final String? semanticLabel;

  const ArchImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.topCenter,
    this.borderRadius = AppRadius.arch,
    this.errorIcon = Icons.checkroom_outlined,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    Widget errorFallback() => Container(
      width: width,
      height: height,
      color: AppColors.paperDeep,
      alignment: Alignment.center,
      child: Icon(
        errorIcon ?? Icons.checkroom_outlined,
        size: 28,
        color: AppColors.textMuted,
      ),
    );

    // A bundled asset is read locally, so it cannot stall; a remote one goes
    // through the cache, and is decoded at the size it is drawn rather than
    // the size it was uploaded — a 156px tile must not hold a 13MB bitmap.
    final Widget image = imageUrl.startsWith('assets/')
        ? Image.asset(
            imageUrl,
            fit: fit,
            alignment: alignment,
            errorBuilder: (context, error, stack) => errorFallback(),
          )
        : CachedNetworkImage(
            imageUrl: imageUrl,
            fit: fit,
            alignment: alignment,
            memCacheWidth: width == null
                ? null
                : (width! * MediaQuery.devicePixelRatioOf(context)).round(),
            placeholder: (context, url) =>
                const ShimmerLoading(child: _FillBox()),
            errorWidget: (context, url, error) => errorFallback(),
          );

    return Semantics(
      image: true,
      label: semanticLabel,
      child: ClipRRect(
        borderRadius: borderRadius,
        child: SizedBox(width: width, height: height, child: image),
      ),
    );
  }
}

/// Fills the arch while the image loads.
class _FillBox extends StatelessWidget {
  const _FillBox();

  @override
  Widget build(BuildContext context) {
    return const SizedBox.expand(child: ShimmerBox(borderRadius: 0));
  }
}
