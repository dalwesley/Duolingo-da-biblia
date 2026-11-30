/// Transliteração legível a partir do formato do STEPBible.
///
/// O STEPBible separa sílabas com ponto e marca a tônica com maiúscula
/// (`ye.Hi`, `'E.lo.Him`, `vai.Yo.mer`). Na tela isso parece código.
/// Aqui vira uma palavra só, minúscula, com acento na vogal tônica:
/// `yehí`, `elohím`, `vaiyómer`. O hífen final do maqaf (`vay.hi-`) e o
/// apóstrofo inicial do álef saem; o apóstrofo no meio vira `ʼ`.
///
/// Texto sem ponto e sem maiúscula interna (grego do TAGNT, `Iēsou`) volta
/// como está.
library;

const _acute = {'a': 'á', 'e': 'é', 'i': 'í', 'o': 'ó', 'u': 'ú'};

String readableTranslit(String raw) {
  var s = raw.trim();
  if (s.isEmpty) return s;
  final stepStyle =
      s.contains('.') ||
      s.contains("'") ||
      RegExp(r'[a-z][A-Z]').hasMatch(s);
  if (!stepStyle) return s;

  // Maqaf / prefixo ligado: "vay.hi-" → "vay.hi".
  s = s.replaceAll(RegExp(r'-+$'), '');

  final words = s.split(RegExp(r'\s+'));
  return words.map(_word).join(' ');
}

String _word(String w) {
  final out = StringBuffer();
  final syls = w.split('.').where((x) => x.isNotEmpty).toList();
  // Nomes vêm com a inicial maiúscula também ('E.lo.Him): a tônica é a
  // ÚLTIMA sílaba com maiúscula. Monossílabo não leva acento.
  var tonic = -1;
  if (syls.length > 1) {
    for (var i = 0; i < syls.length; i++) {
      if (syls[i].contains(RegExp(r'[A-Z]'))) tonic = i;
    }
  }
  for (var i = 0; i < syls.length; i++) {
    final syl = syls[i];
    final stressed = i == tonic;
    final lower = syl.toLowerCase();
    if (!stressed) {
      out.write(lower);
      continue;
    }
    var done = false;
    for (final ch in lower.split('')) {
      final acc = done ? null : _acute[ch];
      if (acc != null) {
        out.write(acc);
        done = true;
      } else {
        out.write(ch);
      }
    }
  }
  var r = out.toString();
  r = r.replaceAll(RegExp(r"^'+"), '');
  r = r.replaceAll("'", 'ʼ');
  return r;
}
