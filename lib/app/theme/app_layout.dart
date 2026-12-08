import 'package:flutter/widgets.dart';

/// Window size classes and content widths for adaptive layouts.
///
/// Phones in portrait are narrower than every width here, so they lay out as
/// they always have. Wider windows get a navigation rail, keep content at a
/// readable width in the middle, and split dashboards into two columns.
abstract final class AppLayout {
  /// Window width from which a navigation rail replaces the bottom bar
  /// (Material's medium window class).
  static const double medium = 600;

  /// Window width from which the rail shows its labels beside the icons
  /// (Material's large window class).
  static const double large = 1200;

  /// Widest a column of cards reads well.
  static const double readable = 680;

  /// Widest a form reads well.
  static const double form = 600;

  /// Widest two-column content.
  static const double wide = 1080;

  /// Content width from which a dashboard splits into two columns: each is
  /// then about as wide as a phone's.
  static const double twoColumns = 720;

  /// Gap between two columns.
  static const double columnGap = 24;
}

/// Readable content inside a full-width scroll view.
extension ContentWidth on BoxConstraints {
  /// [padding] widened equally on both sides so what lies between is at
  /// most [maxContent] wide and centred.
  ///
  /// The scroll view keeps the full width, so it scrolls under the pointer
  /// anywhere and its scrollbar stays at the edge. Unchanged when the box is
  /// narrow enough already, as on a phone.
  EdgeInsets centred(
    EdgeInsets padding, [
    double maxContent = AppLayout.readable,
  ]) {
    final extra = (maxWidth - padding.horizontal - maxContent) / 2;
    if (!extra.isFinite || extra <= 0) return padding;
    return padding + EdgeInsets.symmetric(horizontal: extra);
  }

  /// Whether content between [padding] is wide enough for two columns.
  bool fitsTwoColumns(EdgeInsets padding) =>
      maxWidth - padding.horizontal >= AppLayout.twoColumns;
}
