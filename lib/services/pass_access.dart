import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:ol1n_pass/ol1n_pass.dart';

import '../l10n/app_localizations.dart';
import 'entitlement_service.dart';

/// Ol1n Pass in Lexify: opens every paid deck next to the app's own
/// purchases. Builds without the RevenueCat keys have no Pass at all: no SDK
/// start, no button. That covers the desktop builds and the Firebase tester
/// APK, since Play Billing only works for installs from Play.
class PassAccess {
  PassAccess._();

  static const _iosKey = String.fromEnvironment('RC_IOS_KEY');
  static const _androidKey = String.fromEnvironment('RC_ANDROID_KEY');
  static const _keychainGroup = String.fromEnvironment('PASS_KEYCHAIN_GROUP');

  static bool get available =>
      !kIsWeb &&
      ((Platform.isIOS && _iosKey.isNotEmpty) ||
          (Platform.isAndroid && _androidKey.isNotEmpty));

  /// Wires the Pass into [EntitlementService] and starts the SDK. Not awaited
  /// by main(): ownership follows [PassService.hasPass] whenever it arrives.
  static Future<void> init() async {
    if (!available) return;
    final pass = PassService.instance;
    EntitlementService().attachPass(pass.hasPass, restore: pass.restore);
    await pass.init(const PassConfig(
      appSlug: 'lexify',
      revenueCatApiKeyIos: _iosKey,
      revenueCatApiKeyAndroid: _androidKey,
      iosKeychainAccessGroup: _keychainGroup,
      // Lexify on Google Play is offered to families with children: no
      // account login without a parental gate, which this app does not have.
      kidsMode: true,
    ));
  }

  static Future<void> showPaywall(BuildContext context) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (context) {
          final ent = EntitlementService();
          return ListenableBuilder(
            listenable: ent,
            builder: (context, _) {
              final offer = ent.allDecksOffer;
              return PassPaywall(
                appUnlock: offer == null
                    ? null
                    : PassAppUnlock(
                        title: AppLocalizations.of(context).allDecksTitle,
                        price: offer.price,
                        onBuy: () async {
                          await ent.purchaseAllDecks();
                        },
                      ),
                // Yearly is not sold, and link codes need pass-api.
                showYearly: false,
                showLinkCode: false,
              );
            },
          );
        },
      );
}

/// Opens the Pass paywall; nothing when the build has no Pass.
class PassButton extends StatelessWidget {
  const PassButton({super.key});

  @override
  Widget build(BuildContext context) {
    if (!PassAccess.available) return const SizedBox.shrink();
    return TextButton(
      onPressed: () => PassAccess.showPaywall(context),
      child: const Text(
        'OL1N PASS',
        style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
      ),
    );
  }
}
