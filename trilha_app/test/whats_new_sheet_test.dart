import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:trilha_app/l10n/app_language.dart';
import 'package:trilha_app/services/progress_service.dart';
import 'package:trilha_app/services/remote_config_service.dart';
import 'package:trilha_app/widgets/whats_new_sheet.dart';

void main() {
  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ProgressService()),
          ChangeNotifierProvider.value(value: RemoteConfigService.instance),
        ],
        child: MaterialApp(
          locale: const Locale('pt'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => WhatsNew.preview(context),
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('Android: code and Companhia first, 1.1.2 below', (tester) async {
    await open(tester);
    final code = tester.getTopLeft(find.text('Tenho um código')).dy;
    final pair = tester
        .getTopLeft(find.text('Companhia: +5 passos por dia'))
        .dy;
    final old = tester.getTopLeft(find.text('Toda cena nova vale 100%')).dy;
    expect(code, lessThan(pair));
    expect(pair, lessThan(old));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'iPhone: the Plus code is not announced',
    (tester) async {
      await open(tester);
      expect(find.text('Tenho um código'), findsNothing);
      expect(find.text('Companhia: +5 passos por dia'), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
}
