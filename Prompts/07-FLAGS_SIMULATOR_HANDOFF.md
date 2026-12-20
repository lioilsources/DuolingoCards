# 07 — Handoff pro MacBook: otazníky místo vlajek na ploše

Pro session na MacBooku. Na M2 simulátory neběží (DevConventions `shared/infra.md`).

## Co víme

- 29. 11. 2026 ukazovala plocha Lexify 2.4.0 na simulátoru **iPhone 17 Pro, iOS 26.3** u dlaždic
  „??“ místo vlajky (EN → ES-419).
- Data jsou v pořádku: `lib/utils/language_names.dart` má pro `es-419` vlajku 🇲🇽.
- Testovací appka níže kreslí na **iPhone 18 Pro, iOS 27.0** vlajky správně ve všech řádcích,
  tedy i s písmem Lexify (řádek A odpovídá dlaždici).
- Na iOS 26.3 test na M2 nedoběhl. Skutečné zařízení nikdo nezkoušel.

## Co zjistit

1. Spusť Lexify z `main` na simulátoru iOS 26.3 a na iOS 27.0, přidej balíček EN → ES-419, vyfoť plochu.
2. Na iOS 26.3 spusť i testovací appku a porovnej řádky:
   - otazníky i v **B** (systémové písmo): chyba simulátoru, kód neměnit;
   - otazníky jen v **A**, v **C** ne: přidat `Apple Color Emoji` do `fontFamilyFallback`
     (patří do `AppTheme`, ne do widgetu);
   - nikde: chyba je jinde než v písmu, hledej v `lib/widgets/deck_cover_tile.dart`.
3. Když jde o opravu, samostatný PR se screenshotem před a po. Když ne, napiš výsledek session Lexify-M2.

## Testovací appka

`flutter create --platforms=ios flagrepro`, do `pubspec.yaml` stejná závislost `cute_kid_fonts`
jako v Lexify, `lib/main.dart`:

```dart
import 'package:cute_kid_fonts/cute_kid_fonts.dart';
import 'package:flutter/material.dart';

void main() => runApp(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(textTheme: KidTextTheme.apply(ThemeData().textTheme)),
      home: Builder(builder: (context) {
        final kid = Theme.of(context).textTheme.bodyMedium!;
        Widget row(String n, TextStyle s) => Padding(
            padding: const EdgeInsets.all(8),
            child: Text('$n: 🇲🇽 🇩🇪 🇨🇿  24 cards · EN → ES-419 😀', style: s));
        return Scaffold(
            body: SafeArea(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          row('A kid', kid),
          row('B plain', const TextStyle(inherit: false, color: Colors.black, fontSize: 16)),
          row('C kid+emoji', kid.copyWith(fontFamilyFallback: [...?kid.fontFamilyFallback, 'Apple Color Emoji'])),
          row('D emoji first', kid.copyWith(fontFamily: 'Apple Color Emoji', fontFamilyFallback: const [])),
        ])));
      }),
    ));
```
