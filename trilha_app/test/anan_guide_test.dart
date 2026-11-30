import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trilha_app/l10n/app_language.dart';
import 'package:trilha_app/widgets/anan_guide.dart';

void main() {
  testWidgets('guia: Anan, alvo vivo atravessa, alvo comum avança, fim', (
    tester,
  ) async {
    final anan = GlobalKey();
    final bubble = GlobalKey();
    final stage = GlobalKey();
    final bar = GlobalKey();
    var stageTaps = 0;
    var barTaps = 0;
    AnanGuideEnd? end;
    var open = true;

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        // Sem animação contínua (o anel do Anan pulsa sem fim).
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: Stack(
              children: [
                Column(
                  children: [
                    Row(
                      children: [
                        SizedBox(key: anan, width: 52, height: 52),
                        Expanded(child: SizedBox(key: bubble, height: 80)),
                      ],
                    ),
                    const SizedBox(height: 40),
                    GestureDetector(
                      key: stage,
                      onTap: () => stageTaps++,
                      child: Container(
                        width: 300,
                        height: 200,
                        color: Colors.blue,
                      ),
                    ),
                    GestureDetector(
                      key: bar,
                      onTap: () => barTaps++,
                      child: Container(
                        width: 300,
                        height: 60,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
                if (open)
                  Positioned.fill(
                    child: AnanGuide(
                      speaker: anan,
                      bubble: bubble,
                      steps: [
                        // Alvo = o próprio Anan: sem recorte extra.
                        AnanGuideStep(id: 'hello', target: anan, text: 'Oi'),
                        AnanGuideStep(
                          id: 'stage',
                          target: stage,
                          text: 'Palco',
                          live: true,
                        ),
                        AnanGuideStep(id: 'bar', target: bar, text: 'Barra'),
                        const AnanGuideStep(id: 'none', text: 'Sem alvo'),
                      ],
                      onEnd: (e) => setState(() {
                        end = e;
                        open = false;
                      }),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Oi'), findsOneWidget);

    await tester.tapAt(const Offset(10, 560));
    await tester.pumpAndSettle();
    expect(find.text('Palco'), findsOneWidget);

    // Alvo vivo: o toque chega no palco e a fala fica.
    await tester.tapAt(tester.getCenter(find.byKey(stage)));
    await tester.pumpAndSettle();
    expect(stageTaps, 1);
    expect(find.text('Palco'), findsOneWidget);

    await tester.tapAt(const Offset(10, 560));
    await tester.pumpAndSettle();
    expect(find.text('Barra'), findsOneWidget);

    // Alvo comum: o toque não chega nele, só avança.
    await tester.tapAt(tester.getCenter(find.byKey(bar)));
    await tester.pumpAndSettle();
    expect(barTaps, 0);
    expect(find.text('Sem alvo'), findsOneWidget);

    await tester.tapAt(const Offset(10, 560));
    await tester.pumpAndSettle();
    expect(end, AnanGuideEnd.done);
    expect(tester.takeException(), isNull);
  });
}
