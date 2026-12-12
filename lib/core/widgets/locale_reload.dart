import 'package:flutter/widgets.dart';

/// Calls [onChanged] when the app's language changes while [child] is on
/// screen, so a screen showing server text (a business's menus, the
/// portal's section titles) reads it again in the new language. Not called
/// when the widget first appears.
class ReloadOnLocaleChange extends StatefulWidget {
  final VoidCallback onChanged;
  final Widget child;

  const ReloadOnLocaleChange({super.key, required this.onChanged, required this.child});

  @override
  State<ReloadOnLocaleChange> createState() => _ReloadOnLocaleChangeState();
}

class _ReloadOnLocaleChangeState extends State<ReloadOnLocaleChange> {
  Locale? _locale;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    if (_locale != null && _locale != locale) widget.onChanged();
    _locale = locale;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
