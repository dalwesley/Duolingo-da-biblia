import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trilha_app/l10n/app_language.dart';
import 'package:trilha_app/theme/app_theme.dart';
import 'package:trilha_app/widgets/genesis_hold.dart';

/// O prólogo passa sozinho, sem toque, e avisa quando o Anan terminou de
/// falar (a tela mostra o botão de seguir). Os textos cabem entre a barra
/// do topo e o rodapé, até em tela pequena.
void main() {
  for (final size in const [Size(390, 844), Size(320, 568)]) {
    testWidgets('chega ao Anan e avisa ($size)', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var spoken = false;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pt'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.dark,
          home: Scaffold(
            body: GenesisHold(
              topInset: 54,
              bottomInset: 96,
              onSpoken: () => spoken = true,
            ),
          ),
        ),
      );
      for (var i = 0; i < 160 && !spoken; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(spoken, isTrue);
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);
      final l10n = lookupAppLocalizations(const Locale('pt'));
      final anan = tester.getRect(find.text(l10n.onboardingLightAnan));
      final verse = tester.getRect(find.text(l10n.onboardingLightVerse));
      expect(verse.top, greaterThanOrEqualTo(54));
      expect(anan.bottom, lessThanOrEqualTo(size.height - 96));
      expect(verse.bottom, lessThan(anan.top));
      await tester.pumpWidget(const SizedBox());
    });
  }
}
