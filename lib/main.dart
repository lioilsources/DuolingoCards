import 'package:flutter/material.dart';
import 'l10n/app_localizations.dart';
import 'screens/home_screen.dart';
import 'services/deep_link_service.dart';
import 'theme/app_theme.dart';

void main() {
  DeepLinkService.instance.attach();
  runApp(const LexifyApp());
}

class LexifyApp extends StatelessWidget {
  const LexifyApp({super.key, this.theme});

  /// Replaces [AppTheme.light]. Only the screenshot harness passes one (see
  /// `test_driver/site_app.dart`).
  final ThemeData? theme;

  /// UI languages, English first. Flutter's default resolution hands a device
  /// language we do not ship (German, say) the *first* entry of this list, and
  /// the generated [AppLocalizations.supportedLocales] is alphabetical — which
  /// would make Czech the fallback for the whole world. New languages are
  /// appended; they mirror the App Store listing locales.
  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('cs'),
    Locale('ar'),
    Locale('de'),
    Locale('el'),
    Locale('es'),
    Locale('fr'),
    Locale('he'),
    Locale('hi'),
    Locale('id'),
    Locale('ja'),
    Locale('ko'),
    Locale('pt'),
    Locale.fromSubtags(languageCode: 'pt', countryCode: 'PT'),
    Locale('ru'),
    Locale('tr'),
    Locale('vi'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      navigatorKey: DeepLinkService.instance.navigatorKey,
      // Every user-visible string comes from lib/l10n. The device locale picks
      // the language and anything not shipped falls back to English, so the
      // chrome is always in one language — App Review rejected 2.2.2 for
      // mixing Czech and English on the same screen (guideline 4).
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: supportedLocales,
      theme: theme ?? AppTheme.light(),
      home: const HomeScreen(),
    );
  }
}
