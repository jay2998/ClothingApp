import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_radius.dart';
import 'shimmer_loading.dart';

/// A network image clipped to an arch — fully rounded across the top, flat at
/// the bottom — with a shimmer placeholder and a token-coloured fallback.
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

    return Semantics(
      image: true,
      label: semanticLabel,
      child: ClipRRect(
        borderRadius: borderRadius,
        child: SizedBox(
          width: width,
          height: height,
          child: CachedNetworkImage(
            imageUrl: imageUrl,
            fit: fit,
            alignment: alignment,
            placeholder: (context, url) =>
                const ShimmerLoading(child: _FillBox()),
            errorWidget: (context, url, error) => errorFallback(),
          ),
        ),
      ),
    );
  }
}

/// Fills the arch while the image loads.
class _FillBox extends StatelessWidget {
  const _FillBox();

  @override
  Widget build(BuildContext context) {
    return const SizedBox.expand(
      child: ShimmerBox(borderRadius: 0),
    );
  }
}
