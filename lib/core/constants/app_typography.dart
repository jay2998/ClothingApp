/// Retained for backwards compatibility.
///
/// The design tokens now live in `lib/core/theme/`. This file re-exports the
/// type scale from there, and keeps [AppTypography] working as an alias of
/// [AppTextStyles] so existing imports and call sites keep compiling.
library;

import '../theme/app_text_styles.dart';

export '../theme/app_text_styles.dart';

/// Backwards-compatible alias of [AppTextStyles].
typedef AppTypography = AppTextStyles;
