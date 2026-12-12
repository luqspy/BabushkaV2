import 'package:flutter/material.dart';

/// Brings the first thing a form could not accept into view after a failed
/// save, so the person does not have to hunt for the red message (G10).
///
/// [target] is the field or message to show. [anchor] is something on the
/// same scrolling page that is built for sure (the save button just
/// tapped): pages build lazily, so a field far above may not exist yet, and
/// the page is scrolled up until it does. [focus] then puts the cursor in
/// the field, which also opens the keyboard on phones.
Future<void> revealProblem({
  required GlobalKey target,
  required GlobalKey anchor,
  FocusNode? focus,
}) async {
  // Let the red message appear first.
  await WidgetsBinding.instance.endOfFrame;
  final anchorContext = anchor.currentContext;
  if (anchorContext == null || !anchorContext.mounted) return;
  final position = Scrollable.maybeOf(anchorContext)?.position;
  for (var i = 0; i < 20 && target.currentContext == null; i++) {
    if (position == null || position.pixels <= position.minScrollExtent) break;
    position.jumpTo(
      (position.pixels - position.viewportDimension).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      ),
    );
    await WidgetsBinding.instance.endOfFrame;
  }
  final context = target.currentContext;
  if (context == null || !context.mounted) return;
  final calm = MediaQuery.disableAnimationsOf(context);
  await Scrollable.ensureVisible(
    context,
    // A little space above, so the label is not stuck under the top row.
    alignment: 0.1,
    duration: calm ? Duration.zero : const Duration(milliseconds: 300),
    curve: Curves.easeOutCubic,
  );
  focus?.requestFocus();
}
