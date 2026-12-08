import 'package:flutter/widgets.dart';

import '../../app/theme/app_layout.dart';

/// A [ListView] whose children stay at most [maxWidth] wide, centred.
///
/// The list itself keeps the full width, so wide windows scroll it under
/// the pointer anywhere and show its scrollbar at the edge. Narrow ones, as
/// on a phone, get exactly a `ListView(padding: padding)`.
class ReadableListView extends StatelessWidget {
  const ReadableListView({
    super.key,
    required this.padding,
    required this.children,
    this.maxWidth = AppLayout.readable,
    this.controller,
    this.physics,
    this.keyboardDismissBehavior,
  });

  final EdgeInsets padding;
  final List<Widget> children;

  /// Widest the children get.
  final double maxWidth;

  final ScrollController? controller;
  final ScrollPhysics? physics;
  final ScrollViewKeyboardDismissBehavior? keyboardDismissBehavior;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) => ListView(
        controller: controller,
        physics: physics,
        keyboardDismissBehavior: keyboardDismissBehavior,
        padding: box.centred(padding, maxWidth),
        children: children,
      ),
    );
  }
}
