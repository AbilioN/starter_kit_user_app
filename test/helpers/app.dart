import 'package:flutter/material.dart';
import 'package:starter_kit/core/l10n/l10n.dart';

/// A MaterialApp with the app's localizations, for widget tests.
Widget testApp(Widget home, {Locale locale = const Locale('en')}) => MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    );
