import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';

/// The four-stage order journey, drawn as a vertical dot-and-connector rail
/// with the current stage ringed in terracotta.
///
/// Shared by the track view and the full detail screen so the status flow is
/// described in exactly one place.
class OrderStatusTimeline extends StatelessWidget {
  final String status;
  final DateTime? confirmedAt;
  final DateTime? shippedAt;
  final DateTime? deliveredAt;

  const OrderStatusTimeline({
    super.key,
    required this.status,
    this.confirmedAt,
    this.shippedAt,
    this.deliveredAt,
  });

  static const List<({String key, String label, IconData icon, String desc})>
      _stages = [
    (
      key: 'pending',
      label: 'Order placed',
      icon: Icons.assignment_outlined,
      desc: 'We have received your order and are reviewing it.',
    ),
    (
      key: 'processing',
      label: 'Processing',
      icon: Icons.inventory_2_outlined,
      desc: 'Your pieces are being carefully packed for shipment.',
    ),
    (
      key: 'shipped',
      label: 'Shipped',
      icon: Icons.local_shipping_outlined,
      desc: 'Your order has left our facility and is on its way.',
    ),
    (
      key: 'delivered',
      label: 'Delivered',
      icon: Icons.check_circle_outline_rounded,
      desc: 'Your package has arrived. Enjoy your new pieces!',
    ),
  ];

  bool get _isCancelled => status.toLowerCase() == 'cancelled';

  int get _currentIndex {
    final norm = status.toLowerCase();
    final idx = _stages.indexWhere((s) => s.key == norm);
    return idx == -1 ? 0 : idx;
  }

  DateTime? _stampFor(String key) {
    switch (key) {
      case 'pending':
        return confirmedAt;
      case 'shipped':
        return shippedAt;
      case 'delivered':
        return deliveredAt;
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isCancelled) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Order timeline', style: AppTypography.titleLarge),
          const SizedBox(height: AppSpacing.md),
          for (int i = 0; i < _stages.length; i++)
            _Step(
              stage: _stages[i],
              isCurrent: i == _currentIndex,
              isCompleted: i < _currentIndex,
              isLast: i == _stages.length - 1,
              stamp: _stampFor(_stages[i].key),
            ),
        ],
      ),
    );
  }
}

/// One dot-and-connector row of the rail.
class _Step extends StatelessWidget {
  final ({String key, String label, IconData icon, String desc}) stage;
  final bool isCurrent;
  final bool isCompleted;
  final bool isLast;
  final DateTime? stamp;

  const _Step({
    required this.stage,
    required this.isCurrent,
    required this.isCompleted,
    required this.isLast,
    this.stamp,
  });

  @override
  Widget build(BuildContext context) {
    final isDone = isCompleted || isCurrent;
    final dotColor = isDone ? AppColors.primary : AppColors.border;
    final iconColor = isDone ? AppColors.textLight : AppColors.textMuted;

    final String subtitle;
    if (isCurrent) {
      subtitle = stage.desc;
    } else if (isCompleted) {
      subtitle = stamp != null
          ? '${_prefixFor(stage.key)} ${DateFormat('MMM d').format(stamp!)}'
          : 'Completed';
    } else {
      subtitle = 'Pending';
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                height: 28,
                width: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: dotColor,
                  border: isCurrent
                      ? Border.all(color: AppColors.terracotta, width: 2)
                      : null,
                ),
                alignment: Alignment.center,
                child: Icon(
                  isCompleted ? Icons.check_rounded : stage.icon,
                  size: 15,
                  color: iconColor,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 1.5,
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    color: isCompleted ? AppColors.primary : AppColors.border,
                  ),
                ),
            ],
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    stage.label,
                    style: AppTypography.titleSmall.copyWith(
                      fontSize: 14,
                      color: isDone
                          ? AppColors.textPrimary
                          : AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTypography.caption.copyWith(
                      color: isDone
                          ? AppColors.textSecondary
                          : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _prefixFor(String key) {
    switch (key) {
      case 'pending':
        return 'Placed on';
      case 'shipped':
        return 'Shipped on';
      case 'delivered':
        return 'Delivered on';
      default:
        return '';
    }
  }
}