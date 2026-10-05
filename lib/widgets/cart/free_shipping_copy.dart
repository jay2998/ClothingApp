import '../../core/utils/currency_formatter.dart';
import '../../providers/cart_provider.dart';

/// The free-shipping threshold the bag actually charges against.
///
/// `CartProvider` keeps its threshold private, so it is recovered from the
/// relation the provider itself publishes: while a cart does not yet qualify,
/// `amountNeededForFreeShipping` is exactly `threshold - subtotal`.
///
/// Returns null when the threshold cannot be pinned down — once a cart already
/// qualifies, all the provider says is that the threshold is at or below the
/// subtotal. Callers must then describe the offer without putting a number on
/// it rather than inventing one.
double? freeShippingThresholdFor(CartProvider cart) {
  if (cart.qualifiesForFreeShipping) return null;
  return cart.subtotal + cart.amountNeededForFreeShipping;
}

/// Shipping copy for the free-shipping threshold.
///
/// Formatted through the app's own [CurrencyFormatter], so it reads "Rs." and
/// carries the same number the bag charges against. When the threshold is not
/// recoverable the offer is described without an amount.
String freeShippingCopyFor(CartProvider cart) {
  final threshold = freeShippingThresholdFor(cart);
  if (threshold == null) {
    return 'Complimentary standard shipping on qualifying orders. '
        'Easy 30-day returns on unworn items.';
  }
  return 'Complimentary standard shipping on all orders over '
      '${CurrencyFormatter.format(threshold)}. '
      'Easy 30-day returns on unworn items.';
}