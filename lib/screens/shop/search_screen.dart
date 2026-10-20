import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_radius.dart';
  import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/navigation/app_page_route.dart';
import '../../models/product_model.dart';
import '../../providers/product_provider.dart';
import '../../widgets/common/almino_app_bar.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_chip.dart';
import '../../widgets/common/empty_illustrations.dart';
import '../../widgets/common/pressable_scale.dart';
import 'product_detail_screen.dart';

/// Full-screen search over the collection.
///
/// Everything it shows comes from the products and categories the app has
/// already loaded:
///
///  * recent terms, which live in memory for the life of the process only —
///    nothing is written to storage, and the list starts empty on a cold start;
///  * trending chips built from the loaded categories;
///  * result rows that narrow as the term is typed, matched against the
///    product's own fields.
///
/// Applying a term hands it back to whoever opened the screen, which applies
/// it to the shop's own filter and pops.
class SearchScreen extends StatefulWidget {
  final String initialQuery;

  const SearchScreen({super.key, this.initialQuery = ''});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  /// Recently applied terms, most recent first.
  ///
  /// Deliberately static and unbacked: the list lasts as long as the process
  /// and is never persisted.
  static final List<String> _recent = <String>[];

  /// How many terms are kept.
  static const int _maxRecent = 6;

  /// How many result rows are listed before the term has to be applied. A long
  /// list of near-identical rows is not a useful preview.
  static const int _maxRows = 20;

  late final TextEditingController _controller;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery.trim();
    _controller = TextEditingController(text: _query);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Products whose own fields carry the term.
  List<ProductModel> _matches(List<ProductModel> products) {
    final term = _query.toLowerCase();
    if (term.isEmpty) return const [];

    return products.where((product) {
      return product.title.toLowerCase().contains(term) ||
          (product.description ?? '').toLowerCase().contains(term) ||
          (product.categoryName ?? '').toLowerCase().contains(term) ||
          (product.department ?? '').toLowerCase().contains(term);
    }).toList();
  }

  void _remember(String term) {
    _recent
      ..remove(term)
      ..insert(0, term);
    if (_recent.length > _maxRecent) {
      _recent.removeRange(_maxRecent, _recent.length);
    }
  }

  void _onChanged(String value) {
    setState(() => _query = value.trim());
  }

  /// Fills the field without losing the focus the user is typing into.
  void _fill(String term) {
    _controller
      ..text = term
      ..selection = TextSelection.collapsed(offset: term.length);
    setState(() => _query = term.trim());
  }

  /// Commits the term: the shop filters by it, and the screen closes.
  void _apply() {
    final term = _query.trim();
    if (term.isEmpty) return;

    _remember(term);
    Provider.of<ProductProvider>(context, listen: false).setSearchQuery(term);
    Navigator.pop(context, term);
  }

  void _openProduct(ProductModel product) {
    _remember(_query);
    Navigator.push(
      context,
      AppPageRoute(builder: (_) => ProductDetailScreen(product: product)),
    );
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final products = Provider.of<ProductProvider>(context).allProducts;

    return Scaffold(
      backgroundColor: AppColors.linen,
      appBar: const AlminaAppBar(
        showLogo: false,
        titleText: 'Search',
        showBackButton: true,
      ),
      body: Column(
        children: [
          _buildField(),
          Expanded(
            child: _query.isEmpty
                ? _buildIdle(context, products)
                : _buildResults(context, products),
          ),
        ],
      ),
    );
  }

  Widget _buildField() {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _controller,
        autofocus: true,
        textInputAction: TextInputAction.search,
        onChanged: _onChanged,
        onSubmitted: (_) => _apply(),
        style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: 'Search Almina',
          hintStyle: AppTypography.bodyMedium.copyWith(
            color: AppColors.textMuted,
          ),
          prefixIcon: Icon(
            Icons.search,
            color: AppColors.textMuted,
            size: 20,
          ),
          suffixIcon: _controller.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear search',
                  icon: const Icon(Icons.close, size: 18),
                  color: AppColors.textMuted,
                  onPressed: () {
                    _controller.clear();
                    setState(() => _query = '');
                  },
                ),
          filled: true,
          fillColor: AppColors.surface,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          border: OutlineInputBorder(
            borderRadius: AppRadius.medium,
            borderSide: BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: AppRadius.medium,
            borderSide: BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: AppRadius.medium,
            borderSide: BorderSide(color: AppColors.link, width: 1.2),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Idle: recent terms and trending categories
  // ---------------------------------------------------------------------------

  Widget _buildIdle(BuildContext context, List<ProductModel> products) {
    final categories = Provider.of<ProductProvider>(context).categories;
    if (_recent.isEmpty && categories.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: AppSpacing.xl),
          Center(child: Text('The collection is not loaded yet.')),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        if (_recent.isNotEmpty) ...[
          _sectionHeader('Recent', onClear: () => setState(_recent.clear)),
          for (final term in _recent) _buildRecentRow(context, term),
          const SizedBox(height: AppSpacing.md),
        ],
        if (categories.isNotEmpty) ...[
          _sectionHeader('Trending'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final category in categories)
                  AppChip(
                    label: category.name,
                    isSelected: false,
                    leadingIcon: const Icon(
                      Icons.trending_up_rounded,
                      size: 14,
                    ),
                    unselectedColor: AppColors.paper,
                    unselectedBorderColor: AppColors.border,
                    unselectedTextColor: AppColors.textSecondary,
                    onTap: () => _fill(category.name),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _sectionHeader(String title, {VoidCallback? onClear}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(child: Text(title, style: AppTypography.titleSmall)),
          if (onClear != null)
            TextButton(
              onPressed: onClear,
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 32),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Clear',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRecentRow(BuildContext context, String term) {
    return Dismissible(
      key: ValueKey<String>('recent-$term'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) {
        setState(() => _recent.remove(term));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Removed "$term" from recent searches'),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.pillRadius,
            ),
          ),
        );
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.errorBg,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Icon(Icons.delete_outline, color: AppColors.error, size: 20),
          ],
        ),
      ),
      child: ListTile(
        onTap: () => _fill(term),
        minLeadingWidth: 0,
        leading: Icon(
          Icons.history_rounded,
          size: 20,
          color: AppColors.textMuted,
        ),
        title: Text(
          term,
          style: AppTypography.bodyMedium,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Icon(
          Icons.north_west_rounded,
          size: 16,
          color: AppColors.textMuted,
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Results
  // ---------------------------------------------------------------------------

  Widget _buildResults(BuildContext context, List<ProductModel> products) {
    final matches = _matches(products);

    if (matches.isEmpty) {
      return ListView(
        children: [
          const SizedBox(height: AppSpacing.xl),
          Center(
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.paperDeep,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: const ParcelSnagEmpty(size: 48, strokeWidth: 1.2),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'No matches for "${_query.trim()}"',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    final shown = matches.take(_maxRows).toList();

    return ListView.separated(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      itemCount: shown.length + 1,
      separatorBuilder: (context, index) => Divider(
        height: 1,
        indent: AppSpacing.md,
        endIndent: AppSpacing.md,
        color: AppColors.borderLight,
      ),
      itemBuilder: (context, index) {
        // Trailing row: apply the term to the shop rather than paging one
        // product at a time.
        if (index == shown.length) {
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: PrimaryButton(
              text: matches.length > _maxRows
                  ? 'Search all ${matches.length}'
                  : 'Search',
              onPressed: _apply,
            ),
          );
        }
        return _buildResultRow(context, shown[index]);
      },
    );
  }

  Widget _buildResultRow(BuildContext context, ProductModel product) {
    return PressableScale(
      scaleDown: 0.98,
      onTap: () => _openProduct(product),
      child: Container(
        margin: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm / 2,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: AppColors.borderLight),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: SizedBox(
                  height: 66,
                  width: 54,
                  child: CachedNetworkImage(
                    imageUrl: product.mainImage,
                    fit: BoxFit.cover,
                    // 54px in the result row.
                    memCacheWidth: 162,
                    placeholder: (context, url) =>
                        ColoredBox(color: AppColors.paperDeep),
                    errorWidget: (context, url, error) => ColoredBox(
                      color: AppColors.paperDeep,
                      child: Icon(
                        Icons.checkroom_outlined,
                        size: 22,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      style: AppTypography.titleSmall.copyWith(fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if ((product.categoryName ?? '').isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        product.categoryName!,
                        style: AppTypography.caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      CurrencyFormatter.format(product.price),
                      style: AppTypography.price.copyWith(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

