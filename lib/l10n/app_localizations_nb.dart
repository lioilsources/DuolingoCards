// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Norwegian Bokmål (`nb`).
class AppLocalizationsNb extends AppLocalizations {
  AppLocalizationsNb([String locale = 'nb']) : super(locale);

  @override
  String get appTitle => 'Lexify';

  @override
  String get homeStoreTooltip => 'Kortstokkbutikk';

  @override
  String get homeEmptyTitle => 'Ingen kortstokker ennå';

  @override
  String get homeReorderHint =>
      'Hold inne en kortstokk og dra den for å endre rekkefølgen';

  @override
  String get homeBrowseStore => 'Se kortstokkbutikken';

  @override
  String get homeDownloadingDecks => 'Gjør klar kortstokkene dine…';

  @override
  String get badgeFree => 'Gratis';

  @override
  String get badgeUnlocked => 'Låst opp';

  @override
  String get badgePurchased => 'Kjøpt';

  @override
  String get badgeNew => 'Ny';

  @override
  String get badgePaidDeck => 'Betalt kortstokk';

  @override
  String tileCardsAndPair(int count, String l1, String l2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kort',
      one: '1 kort',
    );
    return '$_temp0 · $l1 → $l2';
  }

  @override
  String tileCardsAndLanguages(int cards, int langs) {
    String _temp0 = intl.Intl.pluralLogic(
      cards,
      locale: localeName,
      other: '$cards kort',
      one: '1 kort',
    );
    String _temp1 = intl.Intl.pluralLogic(
      langs,
      locale: localeName,
      other: '$langs språk',
      one: '1 språk',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String legendKnown(int count) {
    return '$count kan';
  }

  @override
  String legendLearning(int count) {
    return '$count lærer';
  }

  @override
  String legendUnknown(int count) {
    return '$count ukjente';
  }

  @override
  String get storeTitle => 'Kortstokkbutikk';

  @override
  String get storeRestorePurchases => 'Gjenopprett kjøp';

  @override
  String get storeSearchHint => 'Søk i kortstokker…';

  @override
  String storeLoadError(String error) {
    return 'Kunne ikke laste inn kortstokkene: $error';
  }

  @override
  String get storeNoDecks => 'Ingen kortstokker tilgjengelig.';

  @override
  String get storeNothingFound => 'Fant ingenting.';

  @override
  String get retry => 'Prøv igjen';

  @override
  String get buy => 'Kjøp';

  @override
  String buyFor(String price) {
    return 'Kjøp for $price';
  }

  @override
  String get add => 'Legg til';

  @override
  String get addFree => 'Legg til gratis';

  @override
  String get back => 'Tilbake';

  @override
  String get previous => 'Forrige';

  @override
  String get next => 'Neste';

  @override
  String get study => 'Øv';

  @override
  String get download => 'Last ned';

  @override
  String get confirmLanguagesLabel => 'Språk';

  @override
  String get styleSectionTitle => 'Bildestil';

  @override
  String get confirmBuyNote =>
      'Kjøpet låser opp hele kortstokken — alle språk og alle stiler. Denne kombinasjonen legges til på startskjermen din.';

  @override
  String get confirmAddNote =>
      'Denne kombinasjonen legges til på startskjermen din. Du kan når som helst legge til et annet språk eller en annen stil.';

  @override
  String get purchaseFailedToStart => 'Kjøpet kunne ikke startes.';

  @override
  String get addedToHome => 'Lagt til på startskjermen.';

  @override
  String get downloadFailed => 'Nedlastingen mislyktes. Prøv igjen.';

  @override
  String get deckNotPurchased => 'Denne kortstokken er ikke kjøpt.';

  @override
  String downloading(int percent) {
    return 'Laster ned… $percent %';
  }

  @override
  String activeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktive',
      one: '1 aktiv',
    );
    return '$_temp0';
  }

  @override
  String get pickerIKnow => 'Kan';

  @override
  String get pickerLearning => 'Lærer';

  @override
  String get reportIssue => 'Rapporter et problem';

  @override
  String get issueTranslation => 'Oversettelse';

  @override
  String get issueImage => 'Bilde';

  @override
  String get issuePronunciation => 'Uttale';

  @override
  String get issueMeaning => 'Betydning / fakta';

  @override
  String get issueOther => 'Annet';

  @override
  String get feedbackCommentHint => 'Hva er feil? (valgfritt)';

  @override
  String get feedbackSend => 'Send på e-post';

  @override
  String feedbackNoMailApp(String email) {
    return 'Ingen e-postapp er tilgjengelig. Rapporten er kopiert til utklippstavlen — send den til $email.';
  }

  @override
  String feedbackSubject(String key, String slug) {
    return '[Lexify] Problem med kort $key ($slug)';
  }

  @override
  String feedbackBodyDeck(String slug, String version, String title) {
    return 'Kortstokk: $slug v$version ($title)';
  }

  @override
  String feedbackBodyCard(String key) {
    return 'Kort: $key';
  }

  @override
  String feedbackBodyLanguages(String l1, String l2) {
    return 'Språk: $l1 → $l2';
  }

  @override
  String feedbackBodyShown(String foreign, String native) {
    return 'Vist: $foreign / $native';
  }

  @override
  String feedbackBodyStyle(String style) {
    return 'Stil: $style';
  }

  @override
  String feedbackBodyIssue(String issue) {
    return 'Problemtype: $issue';
  }

  @override
  String feedbackClipboardTo(String email) {
    return 'Til: $email';
  }

  @override
  String get pronounce => 'Uttal';

  @override
  String get installVoice => 'Installer stemme';

  @override
  String noVoiceInstalled(String lang) {
    return 'Ingen stemme for «$lang» er installert. Legg til en under Innstillinger → Tilgjengelighet → Opplest innhold → Stemmer, og prøv igjen.';
  }

  @override
  String get playPronunciation => 'Spill av uttale';

  @override
  String get swipeNext => 'NESTE';

  @override
  String get swipeBack => 'TILBAKE';

  @override
  String get showTranslation => 'Vis oversettelse';

  @override
  String get showOriginal => 'Vis original';

  @override
  String get noCards => 'Ingen kort';

  @override
  String get deckHasNoCards => 'Denne kortstokken har ingen kort.';

  @override
  String get flashcards => 'Gloser';

  @override
  String get stylePhoto => 'Foto';

  @override
  String get stylePhotoDesc => 'Skarpt fotografi, nærmest virkeligheten';

  @override
  String get styleInk => 'Pensel og tusj';

  @override
  String get styleInkDesc => 'Penselstrøk, bart papir, én fargeaksent';

  @override
  String get stylePastel => 'Pastell';

  @override
  String get stylePastelDesc => 'Tørrpastell på tonet papir';

  @override
  String get styleWatercolor => 'Akvarell';

  @override
  String get styleWatercolorDesc =>
      'Flytende laseringer, papiret skinner gjennom';

  @override
  String get styleFlag => 'Flagg';

  @override
  String get styleFlagDesc => 'De ekte nasjonalflaggene';

  @override
  String get stylePonyCartoon => 'Tegneserie';

  @override
  String get stylePonyCartoonDesc => 'Fargerik tegneserieillustrasjon';

  @override
  String get styleStorybook => 'Bildebok';

  @override
  String get styleStorybookDesc => 'Myk bokillustrasjon';

  @override
  String get stylePonyWatercolor => 'Akvarell – myk';

  @override
  String get stylePonyWatercolorDesc => 'Myk akvarellmaleri';

  @override
  String get stylePonyOil => 'Oljemaleri';

  @override
  String get stylePonyOilDesc => 'Tykke penselstrøk på lerret';

  @override
  String get styleIllustriousOil => 'Olje – impasto';

  @override
  String get styleIllustriousOilDesc => 'Tykk impastomaling, chiaroscuro';

  @override
  String get styleAnime => 'Anime';

  @override
  String get styleAnimeDesc => 'Japansk animetegning';

  @override
  String get styleFlat => 'Flat vektor';

  @override
  String get styleFlatDesc => 'Flate farger og rene former';

  @override
  String get styleUkiyoe => 'Ukiyo-e';

  @override
  String get styleUkiyoeDesc => 'Japansk tresnitt';

  @override
  String get styleMucha => 'Jugend (Mucha)';

  @override
  String get styleMuchaDesc => 'Ornamental jugendstil med gullaksenter';

  @override
  String get styleVanGogh => 'Van Gogh';

  @override
  String get styleVanGoghDesc => 'Postimpresjonistiske virvlende strøk';

  @override
  String get styleVectorFlat => 'Geometriske former';

  @override
  String get styleVectorFlatDesc => 'Skarpe, flate former med rene konturer';

  @override
  String get styleGouache => 'Gouache';

  @override
  String get styleGouacheDesc => 'Dekkende matt maling i sterke farger';

  @override
  String get styleWatercolorWet => 'Våt akvarell';

  @override
  String get styleWatercolorWetDesc =>
      'Farger som flyter mykt utover vått papir';

  @override
  String get styleWatercolorInkLine => 'Tusj og akvarell';

  @override
  String get styleWatercolorInkLineDesc =>
      'Fine tusjlinjer med lette akvarelllaseringer';

  @override
  String get styleEtching => 'Radering';

  @override
  String get styleEtchingDesc => 'Fine graverte linjer, som i et gammelt trykk';

  @override
  String get styleLinocut => 'Linosnitt';

  @override
  String get styleLinocutDesc => 'Kraftige utskårne former trykt i få farger';

  @override
  String get styleCrayon => 'Fargekritt';

  @override
  String get styleCrayonDesc => 'Voksaktige kritstrøk, som i en barnetegning';

  @override
  String get styleLowPoly => 'Low poly';

  @override
  String get styleLowPolyDesc => 'Bygget av flatt fargelagte trekanter';

  @override
  String get styleClaymation => 'Modellervoks';

  @override
  String get styleClaymationDesc => 'Formet av myk modellervoks';

  @override
  String get styleStickerCollage => 'Klistremerkecollage';

  @override
  String get styleStickerCollageDesc => 'Utklipte klistremerker med hvit kant';

  @override
  String get stylePressedFlowers => 'Pressede blomster';

  @override
  String get stylePressedFlowersDesc => 'Laget av tørkede kronblader og blader';

  @override
  String get stylePaperSculptureLayered => 'Papirklipp';

  @override
  String get stylePaperSculptureLayeredDesc =>
      'Lag av utklipt papir med myke skygger';

  @override
  String get stylePolishPoster => 'Retroplakat';

  @override
  String get stylePolishPosterDesc =>
      'Dristig plakatkunst fra midten av 1900-tallet';

  @override
  String get styleChalkboard => 'Tavle';

  @override
  String get styleChalkboardDesc => 'Kritttegning på en mørk tavle';

  @override
  String get styleBlueprint => 'Blåkopi';

  @override
  String get styleBlueprintDesc => 'Hvite tekniske linjer på blå bunn';

  @override
  String get styleIllumination => 'Illuminert manuskript';

  @override
  String get styleIlluminationDesc => 'Middelaldersk bokkunst med bladgull';

  @override
  String get styleRackham => 'Eventyrtusj';

  @override
  String get styleRackhamDesc =>
      'Fine tusjlinjer og dempede lavering som i gamle eventyrbøker';

  @override
  String get styleMoebius => 'Tegneserielinjer';

  @override
  String get styleMoebiusDesc => 'Rene tegneserielinjer og klare flate farger';

  @override
  String get styleHiroshige => 'Tresnitt';

  @override
  String get styleHiroshigeDesc => 'Japansk landskapstrykk med myke overganger';

  @override
  String get langAr => 'Arabisk';

  @override
  String get langCs => 'Tsjekkisk';

  @override
  String get langDe => 'Tysk';

  @override
  String get langEl => 'Gresk';

  @override
  String get langEn => 'Engelsk';

  @override
  String get langEs419 => 'Spansk';

  @override
  String get langFr => 'Fransk';

  @override
  String get langHe => 'Hebraisk';

  @override
  String get langHi => 'Hindi';

  @override
  String get langId => 'Indonesisk';

  @override
  String get langJa => 'Japansk';

  @override
  String get langKo => 'Koreansk';

  @override
  String get langPtBR => 'Portugisisk';

  @override
  String get langRu => 'Russisk';

  @override
  String get langTr => 'Tyrkisk';

  @override
  String get langVi => 'Vietnamesisk';

  @override
  String get langZhCN => 'Kinesisk';

  @override
  String get allDecksTitle => 'Alle kortstokker';

  @override
  String get allDecksSubtitle =>
      'Alle kortstokker, også de som legges til senere';

  @override
  String allDecksCredited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Du har allerede $count kortstokker, vi har trukket dem fra',
      one: 'Du har allerede 1 kortstokk, vi har trukket den fra',
    );
    return '$_temp0';
  }

  @override
  String get confirmBuyAllNote =>
      'Kjøpet låser opp alle kortstokker, også de som legges til senere — alle språk og alle stiler. Denne kombinasjonen legges til startskjermen din.';

  @override
  String get langBg => 'Bulgarsk';

  @override
  String get langDa => 'Dansk';

  @override
  String get langHr => 'Kroatisk';

  @override
  String get langIt => 'Italiensk';

  @override
  String get langNb => 'Norsk';

  @override
  String get langNl => 'Nederlandsk';

  @override
  String get langPl => 'Polsk';

  @override
  String get langRo => 'Rumensk';

  @override
  String get langSk => 'Slovakisk';

  @override
  String get langSl => 'Slovensk';

  @override
  String get langSr => 'Serbisk';

  @override
  String get langSv => 'Svensk';

  @override
  String get langUk => 'Ukrainsk';

  @override
  String get settingsTitle => 'Innstillinger';

  @override
  String get statsToggle => 'Anonym bruksstatistikk';

  @override
  String get statsToggleSubtitle =>
      'Hjelper oss å forbedre appen. Ingen konto, ingen identifikator, ingenting du skriver. Slår du den av, slettes det som ikke er sendt ennå.';

  @override
  String get rateApp => 'Vurder appen';
}
