import 'package:app_rs_dart/ffi/settings.dart'
    show OnboardingStatus, Settings, SettingsDb, WalletFundingState;
import 'package:flutter/foundation.dart';
import 'package:lexeapp/currency_format.dart'
    show BitcoinDisplayUnit, applyShowSatsUnit;
import 'package:lexeapp/notifier_ext.dart' show ValueNotifierExt;
import 'package:lexeapp/prelude.dart';

/// Lexe App settings
class LxSettings {
  factory LxSettings(final SettingsDb db) {
    final settings = db.read();

    final locale = ValueNotifier(settings.locale);
    final fiatCurrency = ValueNotifier(settings.fiatCurrency);
    final showSplitBalances = ValueNotifier(settings.showSplitBalances);
    final showSatsUnit = ValueNotifier(settings.showSatsUnit);
    final onboardingStatus = ValueNotifier(settings.onboardingStatus);

    applyShowSatsUnit(settings.showSatsUnit);

    return LxSettings._(
      db,
      locale,
      fiatCurrency,
      showSplitBalances,
      showSatsUnit,
      onboardingStatus,
    );
  }

  LxSettings._(
    this._db,
    this._locale,
    this._fiatCurrency,
    this._showSplitBalances,
    this._showSatsUnit,
    this._onboardingStatus,
  );

  final SettingsDb _db;

  final ValueNotifier<String?> _locale;
  ValueListenable<String?> get locale => this._locale;

  final ValueNotifier<String?> _fiatCurrency;
  ValueListenable<String?> get fiatCurrency => this._fiatCurrency;

  final ValueNotifier<bool?> _showSplitBalances;
  ValueListenable<bool?> get showSplitBalances => this._showSplitBalances;

  final ValueNotifier<bool?> _showSatsUnit;
  ValueListenable<bool?> get showSatsUnit => this._showSatsUnit;

  /// The currently selected Bitcoin amount display unit.
  BitcoinDisplayUnit get bitcoinDisplayUnit =>
      BitcoinDisplayUnit.fromShowSatsUnit(this._showSatsUnit.value);

  final ValueNotifier<OnboardingStatus?> _onboardingStatus;
  ValueListenable<OnboardingStatus?> get onboardingStatus =>
      this._onboardingStatus;

  /// Convenience getter for wallet funding state.
  /// Defaults to [WalletFundingState.nonFunded] if onboarding status is null.
  WalletFundingState get walletFundingState =>
      this._onboardingStatus.value?.walletFundingState ??
      WalletFundingState.nonFunded;

  void reset() {
    this._db.reset();

    applyShowSatsUnit(null);
    this._locale.value = null;
    this._fiatCurrency.value = null;
    this._showSplitBalances.value = null;
    this._showSatsUnit.value = null;
    this._onboardingStatus.value = null;
  }

  /// Toggle between ₿-prefixed amounts and the "sats" suffix.
  FfiResult<void> toggleBitcoinDisplayUnit() {
    final next = this.bitcoinDisplayUnit == BitcoinDisplayUnit.bitcoinSymbol
        ? BitcoinDisplayUnit.sats
        : BitcoinDisplayUnit.bitcoinSymbol;
    return this.update(Settings(showSatsUnit: next.showSatsUnit));
  }

  FfiResult<void> update(final Settings update) {
    // Update Rust SettingsDb persistence layer.
    final result = Result.tryFfi(() => this._db.update(update: update));
    if (result.isErr) {
      return result;
    }

    // Apply the display-unit global before notifying listeners so rebuilt
    // widgets format amounts with the new unit.
    if (update.showSatsUnit != null) {
      applyShowSatsUnit(update.showSatsUnit);
    }

    // Update ValueNotifier's
    this._locale.update(update.locale);
    this._fiatCurrency.update(update.fiatCurrency);
    this._showSplitBalances.update(update.showSplitBalances);
    this._showSatsUnit.update(update.showSatsUnit);
    this._onboardingStatus.update(update.onboardingStatus);

    // Can't create an Ok(void), so just return this `result` that conveniently
    // has the right type.
    return result;
  }
}
