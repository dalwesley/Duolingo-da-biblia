import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trilha_app/l10n/app_language.dart';
import 'package:trilha_app/services/invite_deep_link_service.dart';
import 'package:trilha_app/services/plus_code_service.dart';
import 'package:trilha_app/widgets/accept_invite_sheet.dart';
import 'package:trilha_app/widgets/plus_code.dart';

void main() {
  String? codeIn(String? raw) => InviteDeepLinkService.findPlusCode(raw);

  test('acha o código sozinho ou na mensagem', () {
    expect(codeIn(' plus-7k4m9q '), 'PLUS-7K4M9Q');
    expect(codeIn('PLUS7K4M9Q'), 'PLUS-7K4M9Q');
    expect(
      codeIn('Seu código: PLUS-7K4M9Q.\nNo app, toque em Perfil.'),
      'PLUS-7K4M9Q',
    );
  });

  test('texto comum e passe de trilha não viram código de Plus', () {
    expect(codeIn('assine o plus amanha cedo'), isNull);
    expect(codeIn('PLUS-7K4M9QX'), isNull);
    expect(codeIn('AB23CD45'), isNull);
    // Passe de 8 letras que começa com PLUS continua passe.
    expect(codeIn('PLUS7K4M'), isNull);
    expect(InviteDeepLinkService.findTrailGiftCode('PLUS7K4M'), 'PLUS7K4M');
    expect(InviteDeepLinkService.findTrailGiftCode('PLUS-7K4M9Q'), isNull);
    expect(codeIn(null), isNull);
  });

  test('código do visitante fica guardado e sai uma vez', () async {
    SharedPreferences.setMockInitialValues({});
    final links = InviteDeepLinkService.instance;
    links.holdPlusCode('PLUS-7K4M9Q');
    await pumpEventQueue();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('plus_code.pending'), 'PLUS-7K4M9Q');
    expect(links.takePendingPlusCode(), 'PLUS-7K4M9Q');
    expect(links.takePendingPlusCode(), isNull);
    await pumpEventQueue();
    expect(prefs.getString('plus_code.pending'), isNull);
  });

  test('motivos do servidor viram a frase certa', () {
    final l10n = lookupAppLocalizations(const Locale('pt'));
    String say(Object? details) =>
        plusCodeRefusal(l10n, PlusCodeResult.refusal(details));
    expect(say({'reason': 'used'}), l10n.plusCodeUsed);
    expect(say({'reason': 'hasPlus'}), l10n.plusCodeHasPlus);
    expect(say({'reason': 'already'}), l10n.plusCodeAlready);
    expect(say({'reason': 'expired'}), l10n.plusCodeExpired);
    expect(say({'reason': 'novo'}), l10n.plusCodeFailed);
    expect(say(null), l10n.plusCodeFailed);
    expect(
      PlusCodeResult.refusal({'reason': 'expired', 'expiresMs': 1000}).date,
      DateTime.fromMillisecondsSinceEpoch(1000),
    );
  });

  testWidgets('mensagem colada no campo vira só o código', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (_) async => null,
    );
    String? got;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => got = await showAcceptInviteSheet(
              context,
              extract: InviteDeepLinkService.findPlusCode,
              maxLength: null,
              ctaLabel: 'Usar código',
              scan: false,
            ),
            child: const Text('abrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    String shown() =>
        tester.widget<TextField>(find.byType(TextField)).controller!.text;
    await tester.enterText(find.byType(TextField), 'plus-7k4');
    expect(shown(), 'PLUS-7K4');
    // Link não muda: o caminho diferencia maiúsculas.
    await tester.enterText(find.byType(TextField), 'stway://passe/ab23cd45');
    expect(shown(), 'stway://passe/ab23cd45');
    await tester.enterText(
      find.byType(TextField),
      'Obrigado por participar! Seu código: PLUS-7K4M9Q',
    );
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'PLUS-7K4M9Q',
    );
    await tester.tap(find.text('Usar código'));
    await tester.pumpAndSettle();
    expect(got, 'PLUS-7K4M9Q');
  });

  testWidgets('folha de Plus liberado cabe em tela pequena', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: PlusCodeDoneSheet(until: DateTime(2027, 1, 24)),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Peregrino+ liberado até 24 de janeiro'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
