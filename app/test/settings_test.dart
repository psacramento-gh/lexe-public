import 'package:flutter_test/flutter_test.dart';
import 'package:lexeapp/currency_format.dart' as currency_format;
import 'package:lexeapp/design_mode/mocks.dart' show MockSettingsDb;
import 'package:lexeapp/settings.dart' show LxSettings;

void main() {
  setUp(() {
    currency_format.currentDisplayUnit =
        currency_format.BitcoinDisplayUnit.bitcoinSymbol;
  });

  test("toggleBitcoinDisplayUnit switches ₿ and sats formatting", () {
    final settings = LxSettings(MockSettingsDb());

    expect(
      settings.bitcoinDisplayUnit,
      currency_format.BitcoinDisplayUnit.bitcoinSymbol,
    );
    expect(
      currency_format.formatSatsAmount(73000, locale: "en_US"),
      "₿73,000",
    );

    settings.toggleBitcoinDisplayUnit().unwrap();

    expect(
      settings.bitcoinDisplayUnit,
      currency_format.BitcoinDisplayUnit.sats,
    );
    expect(settings.showSatsUnit.value, isTrue);
    expect(
      currency_format.formatSatsAmount(73000, locale: "en_US"),
      "73,000 sats",
    );

    settings.toggleBitcoinDisplayUnit().unwrap();

    expect(
      settings.bitcoinDisplayUnit,
      currency_format.BitcoinDisplayUnit.bitcoinSymbol,
    );
    expect(settings.showSatsUnit.value, isFalse);
    expect(
      currency_format.formatSatsAmount(73000, locale: "en_US"),
      "₿73,000",
    );
  });
}
