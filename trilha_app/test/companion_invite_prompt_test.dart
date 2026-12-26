import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trilha_app/l10n/app_language.dart';
import 'package:trilha_app/services/progress_service.dart';
import 'package:trilha_app/theme/app_theme.dart';
import 'package:trilha_app/widgets/companion_invite_prompt_sheet.dart';

void main() {
  bool due({
    bool enabled = true,
    bool signedIn = true,
    bool sceneCounted = true,
    bool alreadyOffered = false,
    bool hasCompanion = false,
  }) => companionInviteDue(
    enabled: enabled,
    signedIn: signedIn,
    sceneCounted: sceneCounted,
    alreadyOffered: alreadyOffered,
    hasCompanion: hasCompanion,
  );

  test('cabe já na 1ª cena com conta; qualquer trava segura', () {
    expect(due(), isTrue);
    expect(due(enabled: false), isFalse);
    expect(due(signedIn: false), isFalse, reason: 'visitante espera a conta');
    expect(due(sceneCounted: false), isFalse, reason: 'replay ou falha');
    expect(due(alreadyOffered: true), isFalse);
    expect(due(hasCompanion: true), isFalse);
  });

  for (final size in const [Size(320, 568), Size(390, 844)]) {
    testWidgets('folha da 1ª cena cabe em $size e "Agora não" não volta', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final progress = ProgressService();
      String? code = 'x';

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: progress,
          child: MaterialApp(
            locale: const Locale('pt'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: AppTheme.dark,
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () async =>
                    code = await showCompanionInvitePromptSheet(context),
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('abrir'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Chame alguém para caminhar'), findsOneWidget);
      expect(find.textContaining('passos'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Agora não'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(code, isNull);
      expect(progress.companionInviteOffered, isTrue);
    });
  }
}
