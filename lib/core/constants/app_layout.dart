/// Layout extents shared across the app.
class AppLayout {
  AppLayout._();

  /// The widest any screen's content is allowed to get.
  ///
  /// `MaterialApp.builder` wraps the navigator in a centered column of this
  /// width, so a wide window reads as a page rather than a stretched canvas.
  /// Anything full-bleed — hero photographs, banners — is therefore at most
  /// this wide however large the window grows, which is also what bounds how
  /// large such an image ever needs to be decoded.
  static const double contentMaxWidth = 720;
}
