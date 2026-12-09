import '../l10n/l10n_global.dart';
import '../l10n/gen/app_localizations.dart';

/// Jornada do peregrino: os passos de toda a vida levam por lugares da
/// Bíblia, do Éden à Nova Jerusalém. Cada lugar é uma **parada**.
///
/// É a progressão pessoal (só sobe, nunca desce). Não confundir com o
/// nível da caravana (árvores, semanas firmes) nem com o grau da Fornalha.
///
/// Distância entre paradas cresce 100 passos a cada uma:
/// 0, 150, 400, 750, 1200, … (uma cena cheia em Observação ≈ 125 passos).
/// Depois da última, a jornada continua na Nova Jerusalém com o número.
class JourneyStop {
  const JourneyStop._(this.number, this.from, this.to);

  /// Lugares em ordem (a última repete depois do fim).
  static const placeCount = 26;

  /// Número da parada, a partir de 1.
  final int number;

  /// Passos totais em que esta parada foi alcançada.
  final int from;

  /// Passos totais da próxima parada.
  final int to;

  /// Passos totais para chegar à parada [number] (1 = início).
  static int threshold(int number) {
    final n = number - 1;
    if (n <= 0) return 0;
    return 150 * n + 50 * n * (n - 1);
  }

  static JourneyStop forSteps(int steps) {
    final s = steps < 0 ? 0 : steps;
    var n = 1;
    while (threshold(n + 1) <= s) {
      n++;
    }
    return JourneyStop._(n, threshold(n), threshold(n + 1));
  }

  static JourneyStop byNumber(int number) {
    final n = number < 1 ? 1 : number;
    return JourneyStop._(n, threshold(n), threshold(n + 1));
  }

  /// 0–1 até a próxima parada.
  double progress(int steps) {
    final span = to - from;
    if (span <= 0) return 1;
    return ((steps - from) / span).clamp(0.0, 1.0);
  }

  int remaining(int steps) => (to - steps).clamp(0, to - from);

  JourneyStop get next => byNumber(number + 1);

  /// Índice do lugar (0-based), preso no último.
  int get placeIndex => (number - 1) < placeCount ? number - 1 : placeCount - 1;

  /// Passou do último lugar: mostra o número junto do nome.
  bool get beyondEnd => number > placeCount;

  String get name => _place(L10n.current, placeIndex).$1;

  /// Uma linha do que aconteceu ali (momento de chegada, folha da jornada).
  String get line => _place(L10n.current, placeIndex).$2;

  /// Nome com o número quando a jornada já passou do último lugar.
  String get label => beyondEnd ? '$name · $number' : name;

  static (String, String) _place(AppLocalizations l, int i) => switch (i) {
    0 => (l.journeyPlaceEden, l.journeyLineEden),
    1 => (l.journeyPlaceUr, l.journeyLineUr),
    2 => (l.journeyPlaceHaran, l.journeyLineHaran),
    3 => (l.journeyPlaceShechem, l.journeyLineShechem),
    4 => (l.journeyPlaceBethel, l.journeyLineBethel),
    5 => (l.journeyPlaceHebron, l.journeyLineHebron),
    6 => (l.journeyPlaceBeersheba, l.journeyLineBeersheba),
    7 => (l.journeyPlaceEgypt, l.journeyLineEgypt),
    8 => (l.journeyPlaceRedSea, l.journeyLineRedSea),
    9 => (l.journeyPlaceSinai, l.journeyLineSinai),
    10 => (l.journeyPlaceJordan, l.journeyLineJordan),
    11 => (l.journeyPlaceJericho, l.journeyLineJericho),
    12 => (l.journeyPlaceShiloh, l.journeyLineShiloh),
    13 => (l.journeyPlaceElah, l.journeyLineElah),
    14 => (l.journeyPlaceCarmel, l.journeyLineCarmel),
    15 => (l.journeyPlaceNineveh, l.journeyLineNineveh),
    16 => (l.journeyPlaceBabylon, l.journeyLineBabylon),
    17 => (l.journeyPlaceBethlehem, l.journeyLineBethlehem),
    18 => (l.journeyPlaceNazareth, l.journeyLineNazareth),
    19 => (l.journeyPlaceCapernaum, l.journeyLineCapernaum),
    20 => (l.journeyPlaceGethsemane, l.journeyLineGethsemane),
    21 => (l.journeyPlaceJerusalem, l.journeyLineJerusalem),
    22 => (l.journeyPlaceAntioch, l.journeyLineAntioch),
    23 => (l.journeyPlaceRome, l.journeyLineRome),
    24 => (l.journeyPlacePatmos, l.journeyLinePatmos),
    _ => (l.journeyPlaceNewJerusalem, l.journeyLineNewJerusalem),
  };
}
