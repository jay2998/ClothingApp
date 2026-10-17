import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_motion.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_typography.dart';

/// A horizontal segmented control: one row of equal-width segments with a
/// single selection, drawn as a filled pill inside a quiet track.
///
/// Used for the shop's gender tabs (All / Men / Women / Kids). Motion is
/// dropped when the platform asks for reduced motion.
class SegmentedControl extends StatelessWidget {
  final List<String> segments;
  final String value;
  final ValueChanged<String> onChanged;

  /// Height of the whole track.
  final double height;

  const SegmentedControl({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.height = 40,
  });

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.isReduced(context) ? Duration.zero : AppMotion.fast;

    return Semantics(
      container: true,
      child: Container(
        height: height,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.paperDeep.withValues(alpha: 0.9),
              AppColors.paperDeep,
            ],
          ),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow.withValues(alpha: 0.12),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            for (final segment in segments)
              Expanded(
                child: _Segment(
                  label: segment,
                  isSelected: segment == value,
                  duration: duration,
                  onTap: () => onChanged(segment),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Duration duration;
  final VoidCallback onTap;

  const _Segment({
    required this.label,
    required this.isSelected,
    required this.duration,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: AnimatedContainer(
            duration: duration,
            curve: AppMotion.enter,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected ? AppColors.ink : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: AppColors.ink.withValues(alpha: 0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: AnimatedDefaultTextStyle(
              duration: duration,
              curve: AppMotion.enter,
              style: AppTypography.buttonSmall.copyWith(
                fontSize: 12.5,
                color: isSelected ? AppColors.textLight : AppColors.textSecondary,
              ),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
