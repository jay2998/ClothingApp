// Contrast audit: every colour pair the app actually places together must
// clear the WCAG AA 4.5:1 body-text threshold.
//
// Run with: flutter test test/contrast_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:e_commerce_app/core/constants/app_colors.dart';

/// WCAG contrast ratio between two colours, 1.0 to 21.0.
double contrast(Color a, Color b) {
  final l1 = a.computeLuminance();
  final l2 = b.computeLuminance();
  final hi = l1 > l2 ? l1 : l2;
  final lo = l1 > l2 ? l2 : l1;
  return (hi + 0.05) / (lo + 0.05);
}

/// Text colours the app puts on light surfaces.
const _texts = <String, Color>{
  'textPrimary': AppColors.textPrimary,
  'textSecondary': AppColors.textSecondary,
  'textMuted': AppColors.textMuted,
  'terracotta': AppColors.terracotta,
  'error': AppColors.error,
  'warning': AppColors.warning,
  'success': AppColors.success,
  'info': AppColors.info,
};

/// Every light surface content can land on.
const _surfaces = <String, Color>{
  'paper': AppColors.paper,
  'linen': AppColors.linen,
  'paperDeep': AppColors.paperDeep,
  'tileRose': AppColors.tileRose,
  'tileSage': AppColors.tileSage,
  'tileSand': AppColors.tileSand,
  'successBg': AppColors.successBg,
  'errorBg': AppColors.errorBg,
  'warningBg': AppColors.warningBg,
  'infoBg': AppColors.infoBg,
};

/// Light colours the app puts on the ink fill.
const _onInk = <String, Color>{
  'textLight': AppColors.textLight,
  'terracottaOnInk': AppColors.terracottaOnInk,
  'saffron': AppColors.saffron,
  'accentGoldBorder': AppColors.accentGoldBorder,
};

void main() {
  test('text on light surfaces clears 4.5:1', () {
    final failures = <String>[];
    for (final t in _texts.entries) {
      for (final s in _surfaces.entries) {
        final ratio = contrast(t.value, s.value);
        if (ratio < 4.5) {
          failures.add(
            '${t.key} (#${_hex(t.value)}) on ${s.key} '
            '(#${_hex(s.value)}) = ${ratio.toStringAsFixed(2)}:1',
          );
        }
      }
    }
    expect(failures, isEmpty, reason: failures.join('\n'));
  });

  test('light text on ink clears 4.5:1', () {
    final failures = <String>[];
    for (final t in _onInk.entries) {
      final ratio = contrast(t.value, AppColors.ink);
      if (ratio < 4.5) {
        failures.add(
          '${t.key} (#${_hex(t.value)}) on ink '
          '(#${_hex(AppColors.ink)}) = ${ratio.toStringAsFixed(2)}:1',
        );
      }
    }
    expect(failures, isEmpty, reason: failures.join('\n'));
  });

  test('the active nav pill is legible', () {
    // The sliding highlight is ink, and the active tab's label is paper.
    expect(
      contrast(AppColors.paper, AppColors.ink),
      greaterThanOrEqualTo(4.5),
    );
    // The unselected tab icons sit muted on the paper pill.
    expect(
      contrast(AppColors.textMuted, AppColors.paper),
      greaterThanOrEqualTo(4.5),
    );
  });

  test('accent text stays legible on every tile', () {
    // The active chip and the eyebrow kicker both place the accent on a tile.
    for (final tile in <Color>[
      AppColors.tileRose,
      AppColors.tileSage,
      AppColors.tileSand,
    ]) {
      expect(
        contrast(AppColors.terracotta, tile),
        greaterThanOrEqualTo(4.5),
        reason: 'terracotta on ${_hex(tile)}',
      );
    }
  });
}

String _hex(Color c) =>
    '${(c.r * 255).round().toRadixString(16).padLeft(2, '0')}'
    '${(c.g * 255).round().toRadixString(16).padLeft(2, '0')}'
    '${(c.b * 255).round().toRadixString(16).padLeft(2, '0')}';
