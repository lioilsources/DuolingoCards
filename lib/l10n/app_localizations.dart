import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_bn.dart';
import 'app_localizations_ca.dart';
import 'app_localizations_cs.dart';
import 'app_localizations_da.dart';
import 'app_localizations_de.dart';
import 'app_localizations_el.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fi.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_gu.dart';
import 'app_localizations_he.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_hr.dart';
import 'app_localizations_hu.dart';
import 'app_localizations_id.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_kn.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_ml.dart';
import 'app_localizations_mr.dart';
import 'app_localizations_ms.dart';
import 'app_localizations_nb.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_or.dart';
import 'app_localizations_pa.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ro.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_sk.dart';
import 'app_localizations_sl.dart';
import 'app_localizations_sv.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_te.dart';
import 'app_localizations_th.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_uk.dart';
import 'app_localizations_ur.dart';
import 'app_localizations_vi.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('bn'),
    Locale('ca'),
    Locale('cs'),
    Locale('da'),
    Locale('de'),
    Locale('el'),
    Locale('en'),
    Locale('es'),
    Locale('fi'),
    Locale('fr'),
    Locale('gu'),
    Locale('he'),
    Locale('hi'),
    Locale('hr'),
    Locale('hu'),
    Locale('id'),
    Locale('it'),
    Locale('ja'),
    Locale('kn'),
    Locale('ko'),
    Locale('ml'),
    Locale('mr'),
    Locale('ms'),
    Locale('nb'),
    Locale('nl'),
    Locale('or'),
    Locale('pa'),
    Locale('pl'),
    Locale('pt'),
    Locale('pt', 'PT'),
    Locale('ro'),
    Locale('ru'),
    Locale('sk'),
    Locale('sl'),
    Locale('sv'),
    Locale('ta'),
    Locale('te'),
    Locale('th'),
    Locale('tr'),
    Locale('uk'),
    Locale('ur'),
    Locale('vi'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Lexify'**
  String get appTitle;

  /// No description provided for @homeStoreTooltip.
  ///
  /// In en, this message translates to:
  /// **'Deck Store'**
  String get homeStoreTooltip;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No decks yet'**
  String get homeEmptyTitle;

  /// No description provided for @homeReorderHint.
  ///
  /// In en, this message translates to:
  /// **'Long-press a deck and drag it to reorder'**
  String get homeReorderHint;

  /// No description provided for @homeBrowseStore.
  ///
  /// In en, this message translates to:
  /// **'Browse the Deck Store'**
  String get homeBrowseStore;

  /// No description provided for @homeDownloadingDecks.
  ///
  /// In en, this message translates to:
  /// **'Getting your decks ready…'**
  String get homeDownloadingDecks;

  /// No description provided for @badgeFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get badgeFree;

  /// No description provided for @badgeUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Unlocked'**
  String get badgeUnlocked;

  /// No description provided for @badgePurchased.
  ///
  /// In en, this message translates to:
  /// **'Purchased'**
  String get badgePurchased;

  /// Store tile badge on a deck published in the last 14 days.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get badgeNew;

  /// No description provided for @badgePaidDeck.
  ///
  /// In en, this message translates to:
  /// **'Paid deck'**
  String get badgePaidDeck;

  /// Home tile subtitle: card count and the language pair as upper-case codes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 card} other{{count} cards}} · {l1} → {l2}'**
  String tileCardsAndPair(int count, String l1, String l2);

  /// Store list subtitle.
  ///
  /// In en, this message translates to:
  /// **'{cards, plural, =1{1 card} other{{cards} cards}} · {langs, plural, =1{1 language} other{{langs} languages}}'**
  String tileCardsAndLanguages(int cards, int langs);

  /// No description provided for @legendKnown.
  ///
  /// In en, this message translates to:
  /// **'{count} known'**
  String legendKnown(int count);

  /// No description provided for @legendLearning.
  ///
  /// In en, this message translates to:
  /// **'{count} learning'**
  String legendLearning(int count);

  /// No description provided for @legendUnknown.
  ///
  /// In en, this message translates to:
  /// **'{count} unknown'**
  String legendUnknown(int count);

  /// No description provided for @storeTitle.
  ///
  /// In en, this message translates to:
  /// **'Deck Store'**
  String get storeTitle;

  /// No description provided for @storeRestorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore Purchases'**
  String get storeRestorePurchases;

  /// No description provided for @storeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search decks…'**
  String get storeSearchHint;

  /// No description provided for @storeLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load decks: {error}'**
  String storeLoadError(String error);

  /// No description provided for @storeNoDecks.
  ///
  /// In en, this message translates to:
  /// **'No decks available.'**
  String get storeNoDecks;

  /// No description provided for @storeNothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found.'**
  String get storeNothingFound;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @buy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get buy;

  /// No description provided for @buyFor.
  ///
  /// In en, this message translates to:
  /// **'Buy for {price}'**
  String buyFor(String price);

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @addFree.
  ///
  /// In en, this message translates to:
  /// **'Add for free'**
  String get addFree;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @study.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get study;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @confirmLanguagesLabel.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get confirmLanguagesLabel;

  /// No description provided for @styleSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Image style'**
  String get styleSectionTitle;

  /// No description provided for @confirmBuyNote.
  ///
  /// In en, this message translates to:
  /// **'Buying unlocks the whole deck — every language and every style. This combination will be added to your home screen.'**
  String get confirmBuyNote;

  /// No description provided for @confirmAddNote.
  ///
  /// In en, this message translates to:
  /// **'This combination will be added to your home screen. You can add another language or style at any time.'**
  String get confirmAddNote;

  /// No description provided for @purchaseFailedToStart.
  ///
  /// In en, this message translates to:
  /// **'The purchase could not be started.'**
  String get purchaseFailedToStart;

  /// No description provided for @addedToHome.
  ///
  /// In en, this message translates to:
  /// **'Added to your home screen.'**
  String get addedToHome;

  /// No description provided for @downloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed. Please try again.'**
  String get downloadFailed;

  /// No description provided for @deckNotPurchased.
  ///
  /// In en, this message translates to:
  /// **'This deck has not been purchased.'**
  String get deckNotPurchased;

  /// No description provided for @downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading… {percent}%'**
  String downloading(int percent);

  /// Badge: how many language/style combinations of this deck are on the home screen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 active} other{{count} active}}'**
  String activeCount(int count);

  /// No description provided for @pickerIKnow.
  ///
  /// In en, this message translates to:
  /// **'I know'**
  String get pickerIKnow;

  /// No description provided for @pickerLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get pickerLearning;

  /// No description provided for @reportIssue.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get reportIssue;

  /// No description provided for @issueTranslation.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get issueTranslation;

  /// No description provided for @issueImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get issueImage;

  /// No description provided for @issuePronunciation.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation'**
  String get issuePronunciation;

  /// No description provided for @issueMeaning.
  ///
  /// In en, this message translates to:
  /// **'Meaning / facts'**
  String get issueMeaning;

  /// No description provided for @issueOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get issueOther;

  /// No description provided for @feedbackCommentHint.
  ///
  /// In en, this message translates to:
  /// **'What is wrong? (optional)'**
  String get feedbackCommentHint;

  /// No description provided for @feedbackSend.
  ///
  /// In en, this message translates to:
  /// **'Send by e-mail'**
  String get feedbackSend;

  /// No description provided for @feedbackNoMailApp.
  ///
  /// In en, this message translates to:
  /// **'No e-mail app is available. The report was copied to the clipboard — please send it to {email}.'**
  String feedbackNoMailApp(String email);

  /// No description provided for @feedbackSubject.
  ///
  /// In en, this message translates to:
  /// **'[Lexify] Card problem {key} ({slug})'**
  String feedbackSubject(String key, String slug);

  /// No description provided for @feedbackBodyDeck.
  ///
  /// In en, this message translates to:
  /// **'Deck: {slug} v{version} ({title})'**
  String feedbackBodyDeck(String slug, String version, String title);

  /// No description provided for @feedbackBodyCard.
  ///
  /// In en, this message translates to:
  /// **'Card: {key}'**
  String feedbackBodyCard(String key);

  /// No description provided for @feedbackBodyLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages: {l1} → {l2}'**
  String feedbackBodyLanguages(String l1, String l2);

  /// No description provided for @feedbackBodyShown.
  ///
  /// In en, this message translates to:
  /// **'Shown: {foreign} / {native}'**
  String feedbackBodyShown(String foreign, String native);

  /// No description provided for @feedbackBodyStyle.
  ///
  /// In en, this message translates to:
  /// **'Style: {style}'**
  String feedbackBodyStyle(String style);

  /// No description provided for @feedbackBodyIssue.
  ///
  /// In en, this message translates to:
  /// **'Issue type: {issue}'**
  String feedbackBodyIssue(String issue);

  /// No description provided for @feedbackClipboardTo.
  ///
  /// In en, this message translates to:
  /// **'To: {email}'**
  String feedbackClipboardTo(String email);

  /// No description provided for @pronounce.
  ///
  /// In en, this message translates to:
  /// **'Pronounce'**
  String get pronounce;

  /// No description provided for @installVoice.
  ///
  /// In en, this message translates to:
  /// **'Install voice'**
  String get installVoice;

  /// No description provided for @noVoiceInstalled.
  ///
  /// In en, this message translates to:
  /// **'No voice for \"{lang}\" is installed. Add one in Settings → Accessibility → Spoken Content → Voices, then try again.'**
  String noVoiceInstalled(String lang);

  /// No description provided for @playPronunciation.
  ///
  /// In en, this message translates to:
  /// **'Play pronunciation'**
  String get playPronunciation;

  /// No description provided for @swipeNext.
  ///
  /// In en, this message translates to:
  /// **'NEXT'**
  String get swipeNext;

  /// No description provided for @swipeBack.
  ///
  /// In en, this message translates to:
  /// **'BACK'**
  String get swipeBack;

  /// No description provided for @showTranslation.
  ///
  /// In en, this message translates to:
  /// **'Show translation'**
  String get showTranslation;

  /// No description provided for @showOriginal.
  ///
  /// In en, this message translates to:
  /// **'Show original'**
  String get showOriginal;

  /// No description provided for @noCards.
  ///
  /// In en, this message translates to:
  /// **'No cards'**
  String get noCards;

  /// No description provided for @deckHasNoCards.
  ///
  /// In en, this message translates to:
  /// **'This deck has no cards.'**
  String get deckHasNoCards;

  /// No description provided for @flashcards.
  ///
  /// In en, this message translates to:
  /// **'Flashcards'**
  String get flashcards;

  /// No description provided for @stylePhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get stylePhoto;

  /// No description provided for @stylePhotoDesc.
  ///
  /// In en, this message translates to:
  /// **'Sharp photograph, closest to real life'**
  String get stylePhotoDesc;

  /// No description provided for @styleInk.
  ///
  /// In en, this message translates to:
  /// **'Brush and ink'**
  String get styleInk;

  /// No description provided for @styleInkDesc.
  ///
  /// In en, this message translates to:
  /// **'Brush strokes, bare paper, one colour accent'**
  String get styleInkDesc;

  /// No description provided for @stylePastel.
  ///
  /// In en, this message translates to:
  /// **'Pastel'**
  String get stylePastel;

  /// No description provided for @stylePastelDesc.
  ///
  /// In en, this message translates to:
  /// **'Dry pastel on tinted paper'**
  String get stylePastelDesc;

  /// No description provided for @styleWatercolor.
  ///
  /// In en, this message translates to:
  /// **'Watercolour'**
  String get styleWatercolor;

  /// No description provided for @styleWatercolorDesc.
  ///
  /// In en, this message translates to:
  /// **'Blooming washes, paper showing through'**
  String get styleWatercolorDesc;

  /// No description provided for @styleFlag.
  ///
  /// In en, this message translates to:
  /// **'Flags'**
  String get styleFlag;

  /// No description provided for @styleFlagDesc.
  ///
  /// In en, this message translates to:
  /// **'The real national flags'**
  String get styleFlagDesc;

  /// No description provided for @stylePonyCartoon.
  ///
  /// In en, this message translates to:
  /// **'Cartoon'**
  String get stylePonyCartoon;

  /// No description provided for @stylePonyCartoonDesc.
  ///
  /// In en, this message translates to:
  /// **'Colourful cartoon illustration'**
  String get stylePonyCartoonDesc;

  /// No description provided for @styleStorybook.
  ///
  /// In en, this message translates to:
  /// **'Storybook'**
  String get styleStorybook;

  /// No description provided for @styleStorybookDesc.
  ///
  /// In en, this message translates to:
  /// **'Soft book illustration'**
  String get styleStorybookDesc;

  /// No description provided for @stylePonyWatercolor.
  ///
  /// In en, this message translates to:
  /// **'Watercolour – soft'**
  String get stylePonyWatercolor;

  /// No description provided for @stylePonyWatercolorDesc.
  ///
  /// In en, this message translates to:
  /// **'Soft watercolour painting'**
  String get stylePonyWatercolorDesc;

  /// No description provided for @stylePonyOil.
  ///
  /// In en, this message translates to:
  /// **'Oil painting'**
  String get stylePonyOil;

  /// No description provided for @stylePonyOilDesc.
  ///
  /// In en, this message translates to:
  /// **'Thick brush strokes on canvas'**
  String get stylePonyOilDesc;

  /// No description provided for @styleIllustriousOil.
  ///
  /// In en, this message translates to:
  /// **'Oil – impasto'**
  String get styleIllustriousOil;

  /// No description provided for @styleIllustriousOilDesc.
  ///
  /// In en, this message translates to:
  /// **'Heavy impasto paint, chiaroscuro'**
  String get styleIllustriousOilDesc;

  /// No description provided for @styleAnime.
  ///
  /// In en, this message translates to:
  /// **'Anime'**
  String get styleAnime;

  /// No description provided for @styleAnimeDesc.
  ///
  /// In en, this message translates to:
  /// **'Japanese anime drawing'**
  String get styleAnimeDesc;

  /// No description provided for @styleFlat.
  ///
  /// In en, this message translates to:
  /// **'Flat vector'**
  String get styleFlat;

  /// No description provided for @styleFlatDesc.
  ///
  /// In en, this message translates to:
  /// **'Flat colours and clean shapes'**
  String get styleFlatDesc;

  /// No description provided for @styleUkiyoe.
  ///
  /// In en, this message translates to:
  /// **'Ukiyo-e'**
  String get styleUkiyoe;

  /// No description provided for @styleUkiyoeDesc.
  ///
  /// In en, this message translates to:
  /// **'Japanese woodblock print'**
  String get styleUkiyoeDesc;

  /// No description provided for @styleMucha.
  ///
  /// In en, this message translates to:
  /// **'Art Nouveau (Mucha)'**
  String get styleMucha;

  /// No description provided for @styleMuchaDesc.
  ///
  /// In en, this message translates to:
  /// **'Ornamental art nouveau with gold accents'**
  String get styleMuchaDesc;

  /// No description provided for @styleVanGogh.
  ///
  /// In en, this message translates to:
  /// **'Van Gogh'**
  String get styleVanGogh;

  /// No description provided for @styleVanGoghDesc.
  ///
  /// In en, this message translates to:
  /// **'Post-impressionist swirling strokes'**
  String get styleVanGoghDesc;

  /// No description provided for @styleVectorFlat.
  ///
  /// In en, this message translates to:
  /// **'Geometric shapes'**
  String get styleVectorFlat;

  /// No description provided for @styleVectorFlatDesc.
  ///
  /// In en, this message translates to:
  /// **'Crisp flat shapes with clean outlines'**
  String get styleVectorFlatDesc;

  /// No description provided for @styleGouache.
  ///
  /// In en, this message translates to:
  /// **'Gouache'**
  String get styleGouache;

  /// No description provided for @styleGouacheDesc.
  ///
  /// In en, this message translates to:
  /// **'Opaque matte paint in bold colours'**
  String get styleGouacheDesc;

  /// No description provided for @styleWatercolorWet.
  ///
  /// In en, this message translates to:
  /// **'Wet watercolour'**
  String get styleWatercolorWet;

  /// No description provided for @styleWatercolorWetDesc.
  ///
  /// In en, this message translates to:
  /// **'Colours bleeding softly into wet paper'**
  String get styleWatercolorWetDesc;

  /// No description provided for @styleWatercolorInkLine.
  ///
  /// In en, this message translates to:
  /// **'Ink & watercolour'**
  String get styleWatercolorInkLine;

  /// No description provided for @styleWatercolorInkLineDesc.
  ///
  /// In en, this message translates to:
  /// **'Fine ink lines with light colour washes'**
  String get styleWatercolorInkLineDesc;

  /// No description provided for @styleEtching.
  ///
  /// In en, this message translates to:
  /// **'Etching'**
  String get styleEtching;

  /// No description provided for @styleEtchingDesc.
  ///
  /// In en, this message translates to:
  /// **'Fine engraved lines, like an old print'**
  String get styleEtchingDesc;

  /// No description provided for @styleLinocut.
  ///
  /// In en, this message translates to:
  /// **'Linocut'**
  String get styleLinocut;

  /// No description provided for @styleLinocutDesc.
  ///
  /// In en, this message translates to:
  /// **'Bold carved shapes printed in few colours'**
  String get styleLinocutDesc;

  /// No description provided for @styleCrayon.
  ///
  /// In en, this message translates to:
  /// **'Crayon'**
  String get styleCrayon;

  /// No description provided for @styleCrayonDesc.
  ///
  /// In en, this message translates to:
  /// **'Waxy crayon strokes, like a child\'s drawing'**
  String get styleCrayonDesc;

  /// No description provided for @styleLowPoly.
  ///
  /// In en, this message translates to:
  /// **'Low poly'**
  String get styleLowPoly;

  /// No description provided for @styleLowPolyDesc.
  ///
  /// In en, this message translates to:
  /// **'Built from flat-shaded triangles'**
  String get styleLowPolyDesc;

  /// No description provided for @styleClaymation.
  ///
  /// In en, this message translates to:
  /// **'Clay'**
  String get styleClaymation;

  /// No description provided for @styleClaymationDesc.
  ///
  /// In en, this message translates to:
  /// **'Modelled from soft plasticine'**
  String get styleClaymationDesc;

  /// No description provided for @styleStickerCollage.
  ///
  /// In en, this message translates to:
  /// **'Sticker collage'**
  String get styleStickerCollage;

  /// No description provided for @styleStickerCollageDesc.
  ///
  /// In en, this message translates to:
  /// **'Cut-out stickers with white edges'**
  String get styleStickerCollageDesc;

  /// No description provided for @stylePressedFlowers.
  ///
  /// In en, this message translates to:
  /// **'Pressed flowers'**
  String get stylePressedFlowers;

  /// No description provided for @stylePressedFlowersDesc.
  ///
  /// In en, this message translates to:
  /// **'Made from dried petals and leaves'**
  String get stylePressedFlowersDesc;

  /// No description provided for @stylePaperSculptureLayered.
  ///
  /// In en, this message translates to:
  /// **'Paper cut-out'**
  String get stylePaperSculptureLayered;

  /// No description provided for @stylePaperSculptureLayeredDesc.
  ///
  /// In en, this message translates to:
  /// **'Layers of cut paper with soft shadows'**
  String get stylePaperSculptureLayeredDesc;

  /// No description provided for @stylePolishPoster.
  ///
  /// In en, this message translates to:
  /// **'Retro poster'**
  String get stylePolishPoster;

  /// No description provided for @stylePolishPosterDesc.
  ///
  /// In en, this message translates to:
  /// **'Bold mid-century poster art'**
  String get stylePolishPosterDesc;

  /// No description provided for @styleChalkboard.
  ///
  /// In en, this message translates to:
  /// **'Chalkboard'**
  String get styleChalkboard;

  /// No description provided for @styleChalkboardDesc.
  ///
  /// In en, this message translates to:
  /// **'Chalk drawing on a dark board'**
  String get styleChalkboardDesc;

  /// No description provided for @styleBlueprint.
  ///
  /// In en, this message translates to:
  /// **'Blueprint'**
  String get styleBlueprint;

  /// No description provided for @styleBlueprintDesc.
  ///
  /// In en, this message translates to:
  /// **'White technical lines on blue'**
  String get styleBlueprintDesc;

  /// No description provided for @styleIllumination.
  ///
  /// In en, this message translates to:
  /// **'Illuminated manuscript'**
  String get styleIllumination;

  /// No description provided for @styleIlluminationDesc.
  ///
  /// In en, this message translates to:
  /// **'Medieval book art with gold leaf'**
  String get styleIlluminationDesc;

  /// No description provided for @styleRackham.
  ///
  /// In en, this message translates to:
  /// **'Fairy-tale ink & wash'**
  String get styleRackham;

  /// No description provided for @styleRackhamDesc.
  ///
  /// In en, this message translates to:
  /// **'Delicate ink lines and muted washes from old fairy-tale books'**
  String get styleRackhamDesc;

  /// No description provided for @styleMoebius.
  ///
  /// In en, this message translates to:
  /// **'Comic line art'**
  String get styleMoebius;

  /// No description provided for @styleMoebiusDesc.
  ///
  /// In en, this message translates to:
  /// **'Clean comic lines and bright flat colours'**
  String get styleMoebiusDesc;

  /// No description provided for @styleHiroshige.
  ///
  /// In en, this message translates to:
  /// **'Woodblock print'**
  String get styleHiroshige;

  /// No description provided for @styleHiroshigeDesc.
  ///
  /// In en, this message translates to:
  /// **'Japanese landscape print with soft gradients'**
  String get styleHiroshigeDesc;

  /// No description provided for @langAr.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get langAr;

  /// No description provided for @langCs.
  ///
  /// In en, this message translates to:
  /// **'Czech'**
  String get langCs;

  /// No description provided for @langDe.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get langDe;

  /// No description provided for @langEl.
  ///
  /// In en, this message translates to:
  /// **'Greek'**
  String get langEl;

  /// No description provided for @langEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get langEn;

  /// No description provided for @langEs419.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get langEs419;

  /// No description provided for @langFr.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get langFr;

  /// No description provided for @langHe.
  ///
  /// In en, this message translates to:
  /// **'Hebrew'**
  String get langHe;

  /// No description provided for @langHi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get langHi;

  /// No description provided for @langId.
  ///
  /// In en, this message translates to:
  /// **'Indonesian'**
  String get langId;

  /// No description provided for @langJa.
  ///
  /// In en, this message translates to:
  /// **'Japanese'**
  String get langJa;

  /// No description provided for @langKo.
  ///
  /// In en, this message translates to:
  /// **'Korean'**
  String get langKo;

  /// No description provided for @langPtBR.
  ///
  /// In en, this message translates to:
  /// **'Portuguese'**
  String get langPtBR;

  /// No description provided for @langRu.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get langRu;

  /// No description provided for @langTr.
  ///
  /// In en, this message translates to:
  /// **'Turkish'**
  String get langTr;

  /// No description provided for @langVi.
  ///
  /// In en, this message translates to:
  /// **'Vietnamese'**
  String get langVi;

  /// No description provided for @langZhCN.
  ///
  /// In en, this message translates to:
  /// **'Chinese'**
  String get langZhCN;

  /// Bundle offer on a paid deck's page: one purchase unlocks every paid deck.
  ///
  /// In en, this message translates to:
  /// **'All decks'**
  String get allDecksTitle;

  /// No description provided for @allDecksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every deck, including ones added later'**
  String get allDecksSubtitle;

  /// Under the All decks price when earlier single-deck purchases lowered it.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You already own 1 deck, we\'ve credited it} other{You already own {count} decks, we\'ve credited them}}'**
  String allDecksCredited(int count);

  /// No description provided for @confirmBuyAllNote.
  ///
  /// In en, this message translates to:
  /// **'Buying unlocks every deck, including ones added later — every language and every style. This combination will be added to your home screen.'**
  String get confirmBuyAllNote;

  /// No description provided for @langBg.
  ///
  /// In en, this message translates to:
  /// **'Bulgarian'**
  String get langBg;

  /// No description provided for @langDa.
  ///
  /// In en, this message translates to:
  /// **'Danish'**
  String get langDa;

  /// No description provided for @langHr.
  ///
  /// In en, this message translates to:
  /// **'Croatian'**
  String get langHr;

  /// No description provided for @langIt.
  ///
  /// In en, this message translates to:
  /// **'Italian'**
  String get langIt;

  /// No description provided for @langNb.
  ///
  /// In en, this message translates to:
  /// **'Norwegian'**
  String get langNb;

  /// No description provided for @langNl.
  ///
  /// In en, this message translates to:
  /// **'Dutch'**
  String get langNl;

  /// No description provided for @langPl.
  ///
  /// In en, this message translates to:
  /// **'Polish'**
  String get langPl;

  /// No description provided for @langRo.
  ///
  /// In en, this message translates to:
  /// **'Romanian'**
  String get langRo;

  /// No description provided for @langSk.
  ///
  /// In en, this message translates to:
  /// **'Slovak'**
  String get langSk;

  /// No description provided for @langSl.
  ///
  /// In en, this message translates to:
  /// **'Slovenian'**
  String get langSl;

  /// No description provided for @langSr.
  ///
  /// In en, this message translates to:
  /// **'Serbian'**
  String get langSr;

  /// No description provided for @langSv.
  ///
  /// In en, this message translates to:
  /// **'Swedish'**
  String get langSv;

  /// No description provided for @langUk.
  ///
  /// In en, this message translates to:
  /// **'Ukrainian'**
  String get langUk;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @statsToggle.
  ///
  /// In en, this message translates to:
  /// **'Anonymous usage statistics'**
  String get statsToggle;

  /// Under the anonymous statistics switch in settings. Shown only on iOS, macOS and desktop builds that measure.
  ///
  /// In en, this message translates to:
  /// **'Helps improve the app. No account, no identifier, nothing you type. Switching off deletes what has not been sent yet.'**
  String get statsToggleSubtitle;

  /// Settings row that opens the App Store page for writing a review. iPhone and iPad only.
  ///
  /// In en, this message translates to:
  /// **'Rate the app'**
  String get rateApp;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'bn',
    'ca',
    'cs',
    'da',
    'de',
    'el',
    'en',
    'es',
    'fi',
    'fr',
    'gu',
    'he',
    'hi',
    'hr',
    'hu',
    'id',
    'it',
    'ja',
    'kn',
    'ko',
    'ml',
    'mr',
    'ms',
    'nb',
    'nl',
    'or',
    'pa',
    'pl',
    'pt',
    'ro',
    'ru',
    'sk',
    'sl',
    'sv',
    'ta',
    'te',
    'th',
    'tr',
    'uk',
    'ur',
    'vi',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'pt':
      {
        switch (locale.countryCode) {
          case 'PT':
            return AppLocalizationsPtPt();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'bn':
      return AppLocalizationsBn();
    case 'ca':
      return AppLocalizationsCa();
    case 'cs':
      return AppLocalizationsCs();
    case 'da':
      return AppLocalizationsDa();
    case 'de':
      return AppLocalizationsDe();
    case 'el':
      return AppLocalizationsEl();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fi':
      return AppLocalizationsFi();
    case 'fr':
      return AppLocalizationsFr();
    case 'gu':
      return AppLocalizationsGu();
    case 'he':
      return AppLocalizationsHe();
    case 'hi':
      return AppLocalizationsHi();
    case 'hr':
      return AppLocalizationsHr();
    case 'hu':
      return AppLocalizationsHu();
    case 'id':
      return AppLocalizationsId();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'kn':
      return AppLocalizationsKn();
    case 'ko':
      return AppLocalizationsKo();
    case 'ml':
      return AppLocalizationsMl();
    case 'mr':
      return AppLocalizationsMr();
    case 'ms':
      return AppLocalizationsMs();
    case 'nb':
      return AppLocalizationsNb();
    case 'nl':
      return AppLocalizationsNl();
    case 'or':
      return AppLocalizationsOr();
    case 'pa':
      return AppLocalizationsPa();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ro':
      return AppLocalizationsRo();
    case 'ru':
      return AppLocalizationsRu();
    case 'sk':
      return AppLocalizationsSk();
    case 'sl':
      return AppLocalizationsSl();
    case 'sv':
      return AppLocalizationsSv();
    case 'ta':
      return AppLocalizationsTa();
    case 'te':
      return AppLocalizationsTe();
    case 'th':
      return AppLocalizationsTh();
    case 'tr':
      return AppLocalizationsTr();
    case 'uk':
      return AppLocalizationsUk();
    case 'ur':
      return AppLocalizationsUr();
    case 'vi':
      return AppLocalizationsVi();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
