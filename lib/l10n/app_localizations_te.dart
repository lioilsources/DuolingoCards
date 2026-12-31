// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Telugu (`te`).
class AppLocalizationsTe extends AppLocalizations {
  AppLocalizationsTe([String locale = 'te']) : super(locale);

  @override
  String get appTitle => 'Lexify';

  @override
  String get homeStoreTooltip => 'డెక్ స్టోర్';

  @override
  String get homeEmptyTitle => 'ఇంకా డెక్‌లు లేవు';

  @override
  String get homeReorderHint =>
      'క్రమం మార్చడానికి డెక్‌ను నొక్కి పట్టుకుని లాగండి';

  @override
  String get homeBrowseStore => 'డెక్ స్టోర్‌ను చూడండి';

  @override
  String get homeDownloadingDecks => 'మీ డెక్‌లను సిద్ధం చేస్తున్నాం…';

  @override
  String get badgeFree => 'ఉచితం';

  @override
  String get badgeUnlocked => 'అన్‌లాక్ అయింది';

  @override
  String get badgePurchased => 'కొనుగోలు చేశారు';

  @override
  String get badgeNew => 'కొత్తది';

  @override
  String get badgePaidDeck => 'చెల్లింపు డెక్';

  @override
  String tileCardsAndPair(int count, String l1, String l2) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count కార్డ్‌లు',
      one: '1 కార్డ్',
    );
    return '$_temp0 · $l1 → $l2';
  }

  @override
  String tileCardsAndLanguages(int cards, int langs) {
    String _temp0 = intl.Intl.pluralLogic(
      cards,
      locale: localeName,
      other: '$cards కార్డ్‌లు',
      one: '1 కార్డ్',
    );
    String _temp1 = intl.Intl.pluralLogic(
      langs,
      locale: localeName,
      other: '$langs భాషలు',
      one: '1 భాష',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String legendKnown(int count) {
    return '$count తెలిసినవి';
  }

  @override
  String legendLearning(int count) {
    return '$count నేర్చుకుంటున్నవి';
  }

  @override
  String legendUnknown(int count) {
    return '$count తెలియనివి';
  }

  @override
  String get storeTitle => 'డెక్ స్టోర్';

  @override
  String get storeRestorePurchases => 'కొనుగోళ్లను పునరుద్ధరించు';

  @override
  String get storeSearchHint => 'డెక్‌లను వెతకండి…';

  @override
  String storeLoadError(String error) {
    return 'డెక్‌లను లోడ్ చేయలేకపోయాం: $error';
  }

  @override
  String get storeNoDecks => 'డెక్‌లు అందుబాటులో లేవు.';

  @override
  String get storeNothingFound => 'ఏమీ కనబడలేదు.';

  @override
  String get retry => 'మళ్లీ ప్రయత్నించు';

  @override
  String get buy => 'కొను';

  @override
  String buyFor(String price) {
    return '$priceకు కొను';
  }

  @override
  String get add => 'జోడించు';

  @override
  String get addFree => 'ఉచితంగా జోడించు';

  @override
  String get back => 'వెనుకకు';

  @override
  String get previous => 'మునుపటి';

  @override
  String get next => 'తదుపరి';

  @override
  String get study => 'నేర్చుకో';

  @override
  String get download => 'డౌన్‌లోడ్';

  @override
  String get confirmLanguagesLabel => 'భాషలు';

  @override
  String get styleSectionTitle => 'చిత్ర శైలి';

  @override
  String get confirmBuyNote =>
      'కొనుగోలుతో మొత్తం డెక్ అన్‌లాక్ అవుతుంది — అన్ని భాషలు, అన్ని శైలులు. ఈ కలయిక మీ హోమ్ స్క్రీన్‌కు జోడించబడుతుంది.';

  @override
  String get confirmAddNote =>
      'ఈ కలయిక మీ హోమ్ స్క్రీన్‌కు జోడించబడుతుంది. మీరు ఎప్పుడైనా మరో భాష లేదా శైలిని జోడించవచ్చు.';

  @override
  String get purchaseFailedToStart => 'కొనుగోలును ప్రారంభించలేకపోయాం.';

  @override
  String get addedToHome => 'హోమ్ స్క్రీన్‌కు జోడించబడింది.';

  @override
  String get downloadFailed =>
      'డౌన్‌లోడ్ విఫలమైంది. దయచేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get deckNotPurchased => 'ఈ డెక్‌ను కొనుగోలు చేయలేదు.';

  @override
  String downloading(int percent) {
    return 'డౌన్‌లోడ్ అవుతోంది… $percent%';
  }

  @override
  String activeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count యాక్టివ్',
      one: '1 యాక్టివ్',
    );
    return '$_temp0';
  }

  @override
  String get pickerIKnow => 'నాకు తెలుసు';

  @override
  String get pickerLearning => 'నేర్చుకుంటున్నాను';

  @override
  String get reportIssue => 'సమస్యను నివేదించు';

  @override
  String get issueTranslation => 'అనువాదం';

  @override
  String get issueImage => 'చిత్రం';

  @override
  String get issuePronunciation => 'ఉచ్చారణ';

  @override
  String get issueMeaning => 'అర్థం / వాస్తవాలు';

  @override
  String get issueOther => 'ఇతర';

  @override
  String get feedbackCommentHint => 'ఏమి తప్పు ఉంది? (ఐచ్ఛికం)';

  @override
  String get feedbackSend => 'ఇ-మెయిల్ ద్వారా పంపు';

  @override
  String feedbackNoMailApp(String email) {
    return 'ఇ-మెయిల్ యాప్ అందుబాటులో లేదు. నివేదిక క్లిప్‌బోర్డ్‌కు కాపీ అయింది — దయచేసి దాన్ని $emailకు పంపండి.';
  }

  @override
  String feedbackSubject(String key, String slug) {
    return '[Lexify] కార్డ్ సమస్య $key ($slug)';
  }

  @override
  String feedbackBodyDeck(String slug, String version, String title) {
    return 'డెక్: $slug v$version ($title)';
  }

  @override
  String feedbackBodyCard(String key) {
    return 'కార్డ్: $key';
  }

  @override
  String feedbackBodyLanguages(String l1, String l2) {
    return 'భాషలు: $l1 → $l2';
  }

  @override
  String feedbackBodyShown(String foreign, String native) {
    return 'చూపినది: $foreign / $native';
  }

  @override
  String feedbackBodyStyle(String style) {
    return 'శైలి: $style';
  }

  @override
  String feedbackBodyIssue(String issue) {
    return 'సమస్య రకం: $issue';
  }

  @override
  String feedbackClipboardTo(String email) {
    return 'వీరికి: $email';
  }

  @override
  String get pronounce => 'ఉచ్చరించు';

  @override
  String get installVoice => 'వాయిస్ ఇన్‌స్టాల్ చేయి';

  @override
  String noVoiceInstalled(String lang) {
    return '\"$lang\" కోసం వాయిస్ ఇన్‌స్టాల్ కాలేదు. సెట్టింగ్‌లు → యాక్సెసిబిలిటీ → స్పోకెన్ కంటెంట్ → వాయిస్‌లలో ఒకటి జోడించి మళ్లీ ప్రయత్నించండి.';
  }

  @override
  String get playPronunciation => 'ఉచ్చారణ వినిపించు';

  @override
  String get swipeNext => 'తదుపరి';

  @override
  String get swipeBack => 'వెనుకకు';

  @override
  String get showTranslation => 'అనువాదం చూపు';

  @override
  String get showOriginal => 'మూలం చూపు';

  @override
  String get noCards => 'కార్డ్‌లు లేవు';

  @override
  String get deckHasNoCards => 'ఈ డెక్‌లో కార్డ్‌లు లేవు.';

  @override
  String get flashcards => 'ఫ్లాష్‌కార్డ్‌లు';

  @override
  String get stylePhoto => 'ఫోటో';

  @override
  String get stylePhotoDesc => 'స్పష్టమైన ఫోటో, వాస్తవానికి అత్యంత దగ్గరగా';

  @override
  String get styleInk => 'కుంచె మరియు సిరా';

  @override
  String get styleInkDesc => 'కుంచె గీతలు, ఖాళీ కాగితం, ఒక రంగు మెరుపు';

  @override
  String get stylePastel => 'పాస్టెల్';

  @override
  String get stylePastelDesc => 'రంగు కాగితంపై పొడి పాస్టెల్';

  @override
  String get styleWatercolor => 'జలవర్ణం';

  @override
  String get styleWatercolorDesc => 'వ్యాపించే జలవర్ణాలు, కాగితం కనిపిస్తుంది';

  @override
  String get styleFlag => 'జెండాలు';

  @override
  String get styleFlagDesc => 'నిజమైన జాతీయ జెండాలు';

  @override
  String get stylePonyCartoon => 'కార్టూన్';

  @override
  String get stylePonyCartoonDesc => 'రంగురంగుల కార్టూన్ చిత్రం';

  @override
  String get styleStorybook => 'కథల పుస్తకం';

  @override
  String get styleStorybookDesc => 'మృదువైన పుస్తక చిత్రం';

  @override
  String get stylePonyWatercolor => 'జలవర్ణం – మృదువు';

  @override
  String get stylePonyWatercolorDesc => 'మృదువైన జలవర్ణ చిత్రం';

  @override
  String get stylePonyOil => 'తైలవర్ణ చిత్రం';

  @override
  String get stylePonyOilDesc => 'కాన్వాస్‌పై మందపాటి కుంచె గీతలు';

  @override
  String get styleIllustriousOil => 'తైలం – ఇంపాస్టో';

  @override
  String get styleIllustriousOilDesc => 'చిక్కటి ఇంపాస్టో రంగు, వెలుగు-నీడ';

  @override
  String get styleAnime => 'అనిమే';

  @override
  String get styleAnimeDesc => 'జపనీస్ అనిమే చిత్రం';

  @override
  String get styleFlat => 'ఫ్లాట్ వెక్టర్';

  @override
  String get styleFlatDesc => 'సమతల రంగులు, శుభ్రమైన ఆకారాలు';

  @override
  String get styleUkiyoe => 'ఉకియో-ఎ';

  @override
  String get styleUkiyoeDesc => 'జపనీస్ చెక్క అచ్చు';

  @override
  String get styleMucha => 'ఆర్ట్ నూవో (ముఖా)';

  @override
  String get styleMuchaDesc => 'బంగారు మెరుపులతో అలంకార ఆర్ట్ నూవో';

  @override
  String get styleVanGogh => 'వాన్ గో';

  @override
  String get styleVanGoghDesc => 'పోస్ట్-ఇంప్రెషనిస్ట్ సుడి గీతలు';

  @override
  String get styleVectorFlat => 'జ్యామితీయ ఆకారాలు';

  @override
  String get styleVectorFlatDesc => 'శుభ్రమైన అంచులతో పదునైన సమతల ఆకారాలు';

  @override
  String get styleGouache => 'గౌచే';

  @override
  String get styleGouacheDesc => 'గాఢ రంగుల్లో అపారదర్శక మ్యాట్ రంగు';

  @override
  String get styleWatercolorWet => 'తడి జలవర్ణం';

  @override
  String get styleWatercolorWetDesc => 'తడి కాగితంపై మెల్లగా విస్తరించే రంగులు';

  @override
  String get styleWatercolorInkLine => 'సిరా మరియు జలవర్ణం';

  @override
  String get styleWatercolorInkLineDesc =>
      'తేలికపాటి రంగు పూతలతో సన్నని సిరా గీతలు';

  @override
  String get styleEtching => 'ఎచింగ్';

  @override
  String get styleEtchingDesc => 'పాత ముద్రణ లాంటి సన్నని చెక్కిన గీతలు';

  @override
  String get styleLinocut => 'లినోకట్';

  @override
  String get styleLinocutDesc =>
      'కొన్ని రంగుల్లో ముద్రించిన బలమైన చెక్కిన ఆకారాలు';

  @override
  String get styleCrayon => 'క్రేయాన్';

  @override
  String get styleCrayonDesc => 'పిల్లల చిత్రం లాంటి మైనపు క్రేయాన్ గీతలు';

  @override
  String get styleLowPoly => 'లో పాలీ';

  @override
  String get styleLowPolyDesc => 'సమతల రంగు త్రిభుజాలతో నిర్మించినది';

  @override
  String get styleClaymation => 'మట్టి';

  @override
  String get styleClaymationDesc => 'మెత్తని ప్లాస్టిసిన్‌తో మలచినది';

  @override
  String get styleStickerCollage => 'స్టిక్కర్ కోలాజ్';

  @override
  String get styleStickerCollageDesc =>
      'తెల్లని అంచులతో కత్తిరించిన స్టిక్కర్లు';

  @override
  String get stylePressedFlowers => 'ఒత్తిన పువ్వులు';

  @override
  String get stylePressedFlowersDesc => 'ఎండిన రేకులు మరియు ఆకులతో చేసినది';

  @override
  String get stylePaperSculptureLayered => 'కాగితం కటౌట్';

  @override
  String get stylePaperSculptureLayeredDesc =>
      'మృదువైన నీడలతో కత్తిరించిన కాగితపు పొరలు';

  @override
  String get stylePolishPoster => 'రెట్రో పోస్టర్';

  @override
  String get stylePolishPosterDesc => '20వ శతాబ్దం మధ్య నాటి బలమైన పోస్టర్ కళ';

  @override
  String get styleChalkboard => 'చాక్‌బోర్డ్';

  @override
  String get styleChalkboardDesc => 'ముదురు బోర్డుపై సుద్ద చిత్రం';

  @override
  String get styleBlueprint => 'బ్లూప్రింట్';

  @override
  String get styleBlueprintDesc => 'నీలం మీద తెల్లని సాంకేతిక గీతలు';

  @override
  String get styleIllumination => 'అలంకరించిన చేతిరాత ప్రతి';

  @override
  String get styleIlluminationDesc => 'బంగారు రేకుతో మధ్యయుగ పుస్తక కళ';

  @override
  String get styleRackham => 'కథల పుస్తకం సిరా చిత్రం';

  @override
  String get styleRackhamDesc =>
      'పాత కథల పుస్తకాల్లా సున్నితమైన సిరా గీతలు మరియు మసక రంగు పూతలు';

  @override
  String get styleMoebius => 'కామిక్ రేఖా చిత్రం';

  @override
  String get styleMoebiusDesc =>
      'శుభ్రమైన కామిక్ గీతలు మరియు ప్రకాశవంతమైన సమతల రంగులు';

  @override
  String get styleHiroshige => 'చెక్క ముద్రణ';

  @override
  String get styleHiroshigeDesc =>
      'మెత్తని రంగు మార్పులతో జపనీస్ ప్రకృతి దృశ్య ముద్రణ';

  @override
  String get langAr => 'అరబిక్';

  @override
  String get langCs => 'చెక్';

  @override
  String get langDe => 'జర్మన్';

  @override
  String get langEl => 'గ్రీక్';

  @override
  String get langEn => 'ఇంగ్లీష్';

  @override
  String get langEs419 => 'స్పానిష్';

  @override
  String get langFr => 'ఫ్రెంచ్';

  @override
  String get langHe => 'హీబ్రూ';

  @override
  String get langHi => 'హిందీ';

  @override
  String get langId => 'ఇండోనేషియన్';

  @override
  String get langJa => 'జపనీస్';

  @override
  String get langKo => 'కొరియన్';

  @override
  String get langPtBR => 'పోర్చుగీస్';

  @override
  String get langRu => 'రష్యన్';

  @override
  String get langTr => 'టర్కిష్';

  @override
  String get langVi => 'వియత్నామీస్';

  @override
  String get langZhCN => 'చైనీస్';

  @override
  String get allDecksTitle => 'అన్ని డెక్‌లు';

  @override
  String get allDecksSubtitle => 'తరువాత చేర్చినవి సహా ప్రతి డెక్';

  @override
  String allDecksCredited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'మీ దగ్గర ఇప్పటికే $count డెక్‌లు ఉన్నాయి, వాటిని తగ్గించాము',
      one: 'మీ దగ్గర ఇప్పటికే 1 డెక్ ఉంది, దాన్ని తగ్గించాము',
    );
    return '$_temp0';
  }

  @override
  String get confirmBuyAllNote =>
      'కొనుగోలుతో తరువాత చేర్చినవి సహా అన్ని డెక్‌లు తెరుచుకుంటాయి — ప్రతి భాష మరియు ప్రతి శైలి. ఈ కలయిక మీ హోమ్ స్క్రీన్‌కు జోడించబడుతుంది.';

  @override
  String get langBg => 'బల్గేరియన్';

  @override
  String get langDa => 'డానిష్';

  @override
  String get langHr => 'క్రొయేషియన్';

  @override
  String get langIt => 'ఇటాలియన్';

  @override
  String get langNb => 'నార్వేజియన్';

  @override
  String get langNl => 'డచ్';

  @override
  String get langPl => 'పోలిష్';

  @override
  String get langRo => 'రొమేనియన్';

  @override
  String get langSk => 'స్లోవాక్';

  @override
  String get langSl => 'స్లోవేనియన్';

  @override
  String get langSr => 'సెర్బియన్';

  @override
  String get langSv => 'స్వీడిష్';

  @override
  String get langUk => 'ఉక్రేనియన్';

  @override
  String get settingsTitle => 'సెట్టింగ్‌లు';

  @override
  String get statsToggle => 'అనామక వినియోగ గణాంకాలు';

  @override
  String get statsToggleSubtitle =>
      'యాప్‌ను మెరుగుపరచడంలో సహాయపడుతుంది. ఖాతా లేదు, గుర్తింపు లేదు, మీరు టైప్ చేసినది ఏదీ లేదు. ఆఫ్ చేస్తే ఇంకా పంపనివి తొలగిపోతాయి.';

  @override
  String get rateApp => 'యాప్‌కు రేట్ చేయండి';
}
