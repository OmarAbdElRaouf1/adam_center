import 'package:flutter/widgets.dart';

/// Rebuilds every open screen once the language changes. `const` widgets
/// that translate with `.tr()` (no dependency on the locale) were otherwise
/// skipped and kept the old language. Nothing is recreated, so scroll
/// positions, form input and the navigation stack stay as they were.
class RebuildOnLocaleChange extends StatefulWidget {
  const RebuildOnLocaleChange({
    super.key,
    required this.locale,
    required this.child,
  });

  final Locale locale;
  final Widget child;

  @override
  State<RebuildOnLocaleChange> createState() => _RebuildOnLocaleChangeState();
}

class _RebuildOnLocaleChangeState extends State<RebuildOnLocaleChange> {
  @override
  void didUpdateWidget(RebuildOnLocaleChange oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.locale == widget.locale) return;
    // After this frame, so nothing is marked dirty mid-build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      void rebuild(Element element) {
        element.markNeedsBuild();
        element.visitChildren(rebuild);
      }

      (context as Element).visitChildren(rebuild);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
