import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';

/// A size selector: a measuring-tape ruler for a full run of sizes, or plain
/// chips when there are only one or two. The chosen size sits in an ink pill;
/// sizes listed in [unavailable] are struck through and cannot be chosen.
///
/// [unavailable] is supplied by the caller — nothing here infers stock.
class SizeRuler extends StatelessWidget {
  /// The sizes the product offers, in display order.
  final List<String> sizes;

  /// The currently chosen size, or null when nothing is chosen yet.
  final String? selected;

  /// Sizes that cannot be selected. Only pass what the model actually reports.
  final Set<String> unavailable;

  final ValueChanged<String> onChanged;
  final String? label;
  final double tickHeight;
  final double itemWidth;

  const SizeRuler({
    super.key,
    required this.sizes,
    required this.selected,
    required this.onChanged,
    this.unavailable = const <String>{},
    this.label,
    this.tickHeight = 10,
    this.itemWidth = 56,
  });

  bool get _isEmpty => sizes.isEmpty;

  /// Nothing to lay out as a tape: one or two sizes read better as chips than
  /// as a ruler carrying one tick.
  bool get _useChips => sizes.length <= 2;

  /// Smallest tappable box, per the platform's minimum target.
  static const double _minTarget = 48;

  @override
  Widget build(BuildContext context) {
    if (_isEmpty) return const SizedBox.shrink();
    if (_useChips) return _buildChips(context);

    return _withLabel(
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final size in sizes) _buildTick(context, size),
          ],
        ),
      ),
    );
  }

  /// Wraps [child] under the optional caption.
  Widget _withLabel(Widget child) {
    if (label == null) return child;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label!, style: AppTypography.caption),
        const SizedBox(height: AppSpacing.xs),
        child,
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Chips — for a product that offers one or two sizes
  // ---------------------------------------------------------------------------

  Widget _buildChips(BuildContext context) {
    return _withLabel(
      Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          for (final size in sizes) _buildChip(context, size),
        ],
      ),
    );
  }

  Widget _buildChip(BuildContext context, String size) {
    final isSelected = size == selected;
    final isUnavailable = unavailable.contains(size);
    final borderColor = isSelected
        ? AppColors.ink
        : (isUnavailable ? AppColors.line : AppColors.lineStrong);

    return Semantics(
      button: !isUnavailable,
      selected: isSelected,
      label: size,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isUnavailable ? null : () => onChanged(size),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: Container(
            // A fixed height with a shrink-wrapped width: the chip is the size
            // of its label, never the width it is offered.
            height: _minTarget,
            constraints: const BoxConstraints(minWidth: _minTarget),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.ink : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(
                color: borderColor,
                width: isSelected ? 1.4 : 1.2,
              ),
            ),
            child: Center(
              widthFactor: 1,
              child: Text(
                size,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.buttonSmall.copyWith(
                  fontSize: 13,
                  color: isUnavailable
                      ? AppColors.textDisabled
                      : (isSelected
                          ? AppColors.textLight
                          : AppColors.textSecondary),
                  decoration: isUnavailable
                      ? TextDecoration.lineThrough
                      : null,
                  decorationColor: AppColors.textDisabled,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Ruler — for a full run of sizes
  // ---------------------------------------------------------------------------

  Widget _buildTick(BuildContext context, String size) {
    final isSelected = size == selected;
    final isUnavailable = unavailable.contains(size);
    final tickColor = isUnavailable
        ? AppColors.textDisabled
        : (isSelected ? AppColors.textPrimary : AppColors.lineStrong);

    return Semantics(
      button: !isUnavailable,
      selected: isSelected,
      label: size,
      child: InkWell(
        onTap: isUnavailable ? null : () => onChanged(size),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        // The whole column counts as the target, so every size is at least
        // 48x48 however short the tick and caption end up.
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: _minTarget,
            minHeight: _minTarget,
          ),
          child: SizedBox(
            width: itemWidth,
            // min-sized on the target, then the tape and its label are centred
            // inside it rather than hanging off the top.
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // The tape tick
                Container(
                  width: isSelected ? 2.5 : 1.5,
                  height: tickHeight,
                  color: tickColor,
                ),
                const SizedBox(height: AppSpacing.xxs),
                // The label, in an ink pill when chosen
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.ink : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    size,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.buttonSmall.copyWith(
                      fontSize: 12,
                      color: isUnavailable
                          ? AppColors.textDisabled
                          : (isSelected
                              ? AppColors.textLight
                              : AppColors.textSecondary),
                      decoration: isUnavailable
                          ? TextDecoration.lineThrough
                          : null,
                      decorationColor: AppColors.textDisabled,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}