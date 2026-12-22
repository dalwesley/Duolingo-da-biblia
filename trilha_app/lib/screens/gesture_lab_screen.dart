import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/question_bank.dart';
import '../data/trail_art.dart';
import '../models/difficulty.dart';
import '../models/trail.dart';
import '../services/content_catalog_service.dart';
import '../services/session_composer.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import '../utils/difficulty_visuals.dart';
import '../utils/layout_utils.dart';
import '../widgets/app_sheet.dart';
import '../widgets/cinematic_icon.dart';
import '../widgets/exercise_feedback_dialog.dart';
import '../widgets/exercise_panel.dart';
import '../widgets/immersive_background.dart';
import '../widgets/relic_panel.dart';
import '../widgets/top_bar.dart';
import '../widgets/ui_primitives.dart';

/// Laboratório de gestos: cada gesto sozinho, em cada modo. Os de hoje vêm
/// do banco real (sorteados); no Conectar, as trilhas do piloto já abrem
/// como Ponte de palavras (cenas) e Ligar pares (Travessia). Os exemplos
/// fixos daqui mostram os gestos novos em qualquer modo.
/// Só em build de desenvolvimento; textos fixos em português de propósito.
class GestureLabScreen extends StatefulWidget {
  const GestureLabScreen({super.key});

  @override
  State<GestureLabScreen> createState() => _GestureLabScreenState();
}

/// Gestos do banco, na ordem da sessão.
const _bankGestures = <(ExerciseType, String)>[
  (ExerciseType.trueFalse, 'Verdadeiro ou falso'),
  (ExerciseType.tap, 'No texto (tocar a palavra)'),
  (ExerciseType.choice, 'Escolha'),
  (ExerciseType.order, 'Ordene'),
  (ExerciseType.complete, 'Complete'),
  (ExerciseType.connect, 'Conecte (o de hoje)'),
];

class _GestureLabScreenState extends State<GestureLabScreen> {
  TrailDifficulty _mode = TrailDifficulty.semente;
  List<BankQuestion>? _bank;
  String? _trail;
  bool _bossOnly = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      await QuestionBank.instance.ensureLoaded();
      final all = await ContentCatalogService.instance.getBankQuestions();
      if (mounted) setState(() => _bank = all);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  static bool _isBoss(BankQuestion q) =>
      q.section.contains('boss') || q.id.contains('-boss');

  List<BankQuestion> _pool(ExerciseType slot) {
    final bank = _bank ?? const <BankQuestion>[];
    return bank
        .where(
          (q) =>
              q.difficulty == _mode &&
              (_trail == null || q.trailSlug == _trail) &&
              (!_bossOnly || _isBoss(q)) &&
              SessionComposer.bankSlot(q) == slot,
        )
        .toList();
  }

  /// Perguntas do banco com o dado novo: `link` (Ponte) ou `pairs` (Pares).
  List<BankQuestion> _pilot({required bool pairs}) {
    final bank = _bank ?? const <BankQuestion>[];
    return bank
        .where(
          (q) =>
              q.difficulty == _mode &&
              (pairs ? q.pairs != null : q.link != null),
        )
        .toList();
  }

  void _playPilot({required bool pairs}) {
    final pool = _pilot(pairs: pairs)..shuffle(Random());
    if (pool.isEmpty) {
      showAppToastFor(context, message: 'Nada publicado nesse modo');
      return;
    }
    _play(pairs ? 'Ligar pares (banco)' : 'Ponte de palavras (banco)', [
      for (final q in pool)
        _LabItem(
          exercise: SessionComposer.fromBankQuestion(q),
          source: '${q.trailSlug} · ${q.section}',
          art: TrailArt.ofScene(q.trailSlug, q.section),
        ),
    ]);
  }

  void _playBank(ExerciseType slot, String label) {
    final pool = _pool(slot)..shuffle(Random());
    if (pool.isEmpty) {
      showAppToastFor(context, message: 'Nenhuma pergunta com esse filtro');
      return;
    }
    final items = [
      for (final q in pool.take(20))
        _LabItem(
          exercise: SessionComposer.fromBankQuestion(q),
          source: '${q.trailSlug} · ${q.section}',
          art: TrailArt.ofScene(q.trailSlug, q.section),
        ),
    ];
    _play(label, items);
  }

  void _play(String title, List<_LabItem> items) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            _GesturePlayScreen(title: title, mode: _mode, items: items),
      ),
    );
  }

  Future<void> _pickTrail() async {
    final slugs = {
      for (final q in _bank ?? const <BankQuestion>[]) q.trailSlug,
    }.toList()..sort();
    final picked = await showAppSheet<String>(
      context,
      builder: (sheet) => AppSheetPanel(
        scrollable: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Todas as trilhas'),
              onTap: () => Navigator.pop(sheet, ''),
            ),
            for (final s in slugs)
              ListTile(
                dense: true,
                title: Text(s),
                selected: s == _trail,
                onTap: () => Navigator.pop(sheet, s),
              ),
          ],
        ),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() => _trail = picked.isEmpty ? null : picked);
  }

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return const SizedBox.shrink();
    final a = Appearance.of(context);

    Widget section(String title, List<Widget> children) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.lg),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RelicChapter(title: title, divided: false),
            const SizedBox(height: AppSpace.sm),
            ...children,
          ],
        ),
      ),
    );

    Widget line(String text) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.sm),
      child: Text(
        text,
        style: AppTypography.body(size: 13, color: a.textSecondary),
      ),
    );

    Widget button(String label, VoidCallback? onTap) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GhostCta(label: label, expanded: true, onTap: onTap),
    );

    final newOnes = _LabSamples.wordBridge(_mode);
    final pairs = _LabSamples.pairs(_mode);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ImmersiveBackground(
        frameChild: false,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.screen,
                ),
                child: TopBar(
                  title: 'Laboratório de gestos',
                  subtitle: 'Cada gesto sozinho, por modo',
                  onBack: () => Navigator.pop(context),
                  leadingGlyph: CinematicGlyph.tune,
                ),
              ),
              Expanded(
                child: ContentFrame(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpace.screen,
                      AppSpace.md,
                      AppSpace.screen,
                      AppSpace.xl,
                    ),
                    children: [
                      section('Modo', [
                        Row(
                          children: [
                            for (final m in TrailDifficulty.values) ...[
                              if (m != TrailDifficulty.values.first)
                                const SizedBox(width: AppSpace.sm),
                              Expanded(
                                child: GhostCta(
                                  label: m == _mode
                                      ? '● ${m.labelPt}'
                                      : m.labelPt,
                                  expanded: true,
                                  borderColor: m == _mode
                                      ? DifficultyVisuals.accentFor(m)
                                      : null,
                                  onTap: () => setState(() => _mode = m),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ]),
                      section('Novos (protótipo)', [
                        line(
                          'Exemplos fixos, em qualquer modo. '
                          'Ponte: toque uma palavra em cada texto. Pares: '
                          'toque um item da esquerda e um da direita; '
                          'toque num par para desfazer; no erro, os pares '
                          'certos ficam travados.',
                        ),
                        button(
                          'Ponte de palavras (${newOnes.length})',
                          () => _play('Ponte de palavras', newOnes),
                        ),
                        button(
                          'Ligar pares · Travessia (${pairs.length})',
                          () => _play('Ligar pares', pairs),
                        ),
                      ]),
                      section('Novos (banco real)', [
                        line(
                          'Perguntas publicadas com Ponte ou Pares no modo '
                          'escolhido, de todas as trilhas do piloto '
                          '(Gênesis 1–11, Gente falha e as cenas -cap que '
                          'ela usa).',
                        ),
                        button(
                          'Ponte de palavras · banco (${_pilot(pairs: false).length})',
                          () => _playPilot(pairs: false),
                        ),
                        button(
                          'Ligar pares · banco (${_pilot(pairs: true).length})',
                          () => _playPilot(pairs: true),
                        ),
                      ]),
                      section('Gestos de hoje (banco real)', [
                        if (_error != null)
                          line('Erro ao carregar o banco: $_error')
                        else if (_bank == null)
                          line('Carregando o banco…')
                        else ...[
                          line(
                            'Sorteia até 20 perguntas do gesto no modo '
                            'escolhido. Trilha: ${_trail ?? 'todas'}'
                            '${_bossOnly ? ' · só Travessia' : ''}.',
                          ),
                          button(
                            _trail == null
                                ? 'Escolher trilha'
                                : 'Trilha: $_trail',
                            _pickTrail,
                          ),
                          button(
                            _bossOnly
                                ? '● Só Travessia'
                                : 'Só Travessia (desligado)',
                            () => setState(() => _bossOnly = !_bossOnly),
                          ),
                          const SizedBox(height: AppSpace.sm),
                          for (final (slot, label) in _bankGestures)
                            button(
                              '$label (${_pool(slot).length})',
                              () => _playBank(slot, label),
                            ),
                        ],
                      ]),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LabItem {
  final Exercise exercise;
  final String source;
  final String? art;

  const _LabItem({required this.exercise, required this.source, this.art});
}

/// Um gesto em sequência: responde, vê o retorno, segue. Erro: tenta de
/// novo; no segundo erro, mostra a resposta.
class _GesturePlayScreen extends StatefulWidget {
  final String title;
  final TrailDifficulty mode;
  final List<_LabItem> items;

  const _GesturePlayScreen({
    required this.title,
    required this.mode,
    required this.items,
  });

  @override
  State<_GesturePlayScreen> createState() => _GesturePlayScreenState();
}

class _GesturePlayScreenState extends State<_GesturePlayScreen> {
  int _index = 0;
  int _round = 0;
  String? _selected;
  bool? _isCorrect;
  bool _showFeedback = false;
  int _misses = 0;

  _LabItem get _item => widget.items[_index];

  void _select(String answer) {
    final ok = _item.exercise.checkAnswer(answer);
    setState(() {
      _selected = answer;
      _isCorrect = ok;
      _showFeedback = true;
      if (!ok) _misses++;
    });
  }

  void _go(int delta) {
    setState(() {
      _index = (_index + delta) % widget.items.length;
      if (_index < 0) _index += widget.items.length;
      _round++;
      _selected = null;
      _isCorrect = null;
      _showFeedback = false;
      _misses = 0;
    });
  }

  void _continue() {
    if (_isCorrect == true || _misses >= 2) {
      _go(1);
      return;
    }
    setState(() {
      _selected = null;
      _isCorrect = null;
      _showFeedback = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tone = DifficultyVisuals.accentFor(widget.mode);
    final accent = Appearance.of(context).onDark
        ? tone
        : DifficultyVisuals.onLight(tone);
    final ex = _item.exercise;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ImmersiveBackground(
        frameChild: false,
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.screen,
                    ),
                    child: TopBar(
                      inline: true,
                      title: widget.title,
                      subtitle:
                          '${widget.mode.labelPt} · ${_index + 1}/'
                          '${widget.items.length} · ${_item.source}',
                      onBack: () => Navigator.pop(context),
                      leadingGlyph: CinematicGlyph.tune,
                      chromeAccent: accent,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Anterior',
                            onPressed: () => _go(-1),
                            icon: const Icon(Icons.chevron_left_rounded),
                          ),
                          IconButton(
                            tooltip: 'Próxima',
                            onPressed: () => _go(1),
                            icon: const Icon(Icons.chevron_right_rounded),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: ExercisePanel(
                      key: ValueKey('${ex.id}-$_round'),
                      exercise: ex,
                      selected: _selected,
                      isCorrect: _isCorrect,
                      showFeedback: _showFeedback,
                      onSelect: _select,
                      accent: accent,
                      hintText: ex.textHint,
                      onRevealHint: () {},
                      revealCorrect: _isCorrect == false && _misses >= 2,
                      index: _index,
                      total: widget.items.length,
                      boardText: ex.passageText,
                      boardRef: ex.reference,
                      stageArt: _item.art,
                    ),
                  ),
                ],
              ),
              if (_showFeedback && _selected != null && _isCorrect != null)
                Positioned.fill(
                  child: ExerciseFeedbackDialog(
                    exercise: ex,
                    selected: _selected!,
                    isCorrect: _isCorrect!,
                    isLast: false,
                    accent: accent,
                    revealAnswer: _misses >= 2,
                    onContinue: _continue,
                    onSkip: () => _go(1),
                    missionSlug: 'lab-gestos',
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Exemplos da Ponte de palavras e do Ligar pares, montados pelo mesmo
/// parser do banco ([Exercise.fromJson]) com os campos novos `link` e
/// `pairs`. Texto bíblico da versão do palco.
class _LabSamples {
  _LabSamples._();

  /// Como no banco: as opções chegam embaralhadas.
  static Exercise _build(Map<String, dynamic> j) {
    final opts = j['options'];
    return Exercise.fromJson({
      ...j,
      if (opts is List) 'options': [...opts]..shuffle(),
    });
  }

  static Map<String, dynamic> _bridge({
    required String id,
    required String prompt,
    required (String, String) a,
    required (String, String) b,
    required List<String> wordsA,
    required List<String> wordsB,
    required (int, int) answer,
    required String why,
    required String wrong,
    List<String> ask = const [],
  }) => {
    'id': id,
    'type': 'connect',
    'prompt': prompt,
    'passageA': {'ref': a.$1, 'text': a.$2},
    'passageB': {'ref': b.$1, 'text': b.$2},
    'link': {
      'a': wordsA,
      'b': wordsB,
      'answer': [answer.$1, answer.$2],
      'why': why,
      if (ask.isNotEmpty) 'ask': true,
    },
    // Passo 2 (Interpretação): a primeira é a certa; o painel embaralha.
    if (ask.isNotEmpty) ...{
      'options': [
        for (var i = 0; i < ask.length; i++) {'id': 'abc'[i], 'text': ask[i]},
      ],
      'correctAnswer': 'a',
    },
    'feedbackCorrect': why,
    'feedbackWrong': {'default': wrong},
  };

  static List<_LabItem> wordBridge(TrailDifficulty mode) {
    final raw = switch (mode) {
      TrailDifficulty.semente => [
        _bridge(
          id: 'lab-wb-sem-1',
          prompt: 'Que palavra volta de um texto para o outro?',
          a: (
            'Gênesis 3:8',
            'E ouviram a voz do Senhor Deus, que andava no jardim à viração '
                'da tarde; e Adão e sua mulher se esconderam da presença do '
                'Senhor Deus entre as árvores do jardim.',
          ),
          b: (
            'Levítico 26:12',
            'Andarei entre vocês, serei o vosso Deus, e vocês serão o meu '
                'povo.',
          ),
          wordsA: ['voz', 'andava', 'esconderam'],
          wordsB: ['Andarei', 'serei', 'povo'],
          answer: (1, 0),
          why: 'O Deus que andava no jardim promete andar no meio do povo.',
          wrong: 'Procure a mesma palavra, com outra forma.',
        ),
        _bridge(
          id: 'lab-wb-sem-2',
          prompt: 'Que palavra volta de um texto para o outro?',
          a: ('Gênesis 1:3', 'Disse Deus: "Que haja luz"; e houve luz.'),
          b: (
            'João 8:12',
            'Jesus lhes falou novamente, dizendo: Eu sou a luz do mundo; quem '
                'me segue não andará nas trevas; antes, terá a luz da vida.',
          ),
          wordsA: ['Disse', 'haja', 'luz'],
          wordsB: ['Eu sou', 'luz', 'andará'],
          answer: (2, 1),
          why: 'A luz do primeiro dia ganha um nome: Jesus é a luz do mundo.',
          wrong: 'Procure a palavra que aparece nos dois.',
        ),
      ],
      TrailDifficulty.caminhada => [
        _bridge(
          id: 'lab-wb-cam-1',
          prompt: 'Que imagem aparece nos dois textos, com outra palavra?',
          a: (
            'João 4:14',
            'Mas aquele que beber da água que eu lhe der nunca mais terá '
                'sede; pelo contrário, a água que eu lhe der será nele uma '
                'fonte a jorrar para a vida eterna.',
          ),
          b: (
            'Jeremias 2:13',
            'Porque o meu povo cometeu dois males: abandonou a mim, que sou o '
                'manancial de águas vivas, e cavou cisternas, cisternas '
                'rotas, que não retêm as águas.',
          ),
          wordsA: ['sede', 'fonte', 'vida eterna'],
          wordsB: ['dois males', 'manancial', 'cisternas'],
          answer: (1, 1),
          why: 'A fonte que Jesus dá é o manancial que o povo abandonou.',
          wrong: 'Cisterna guarda água; o outro texto fala de onde ela nasce.',
        ),
        _bridge(
          id: 'lab-wb-cam-2',
          prompt: 'Que imagem aparece nos dois textos, com outra palavra?',
          a: (
            'Êxodo 17:6',
            'Eis que estarei ali diante de você, sobre a rocha em Horeb; você '
                'a ferirá e dela sairá água, e o povo beberá. Moisés assim o '
                'fez na presença dos anciãos de Israel.',
          ),
          b: (
            '1 Coríntios 10:4',
            'E todos beberam de uma mesma bebida espiritual, pois bebiam de '
                'uma pedra espiritual que os seguia; e essa pedra era Cristo.',
          ),
          wordsA: ['Horeb', 'rocha', 'Moisés'],
          wordsB: ['todos', 'pedra', 'seguia'],
          answer: (1, 1),
          why: 'Paulo relê Horeb: a rocha que deu água era Cristo.',
          wrong: 'Procure de onde saiu a água nos dois textos.',
        ),
      ],
      TrailDifficulty.profundezas => [
        _bridge(
          id: 'lab-wb-pro-1',
          prompt: 'Que promessa do primeiro texto o segundo vê cumprida?',
          a: (
            'Gênesis 3:15',
            'Porei inimizade entre ti e a mulher, entre a tua descendência e '
                'a dela; o descendente dela te ferirá a cabeça, e tu lhe '
                'ferirás o calcanhar.',
          ),
          b: (
            'Romanos 16:20',
            'E o Deus da paz, em breve, esmagará debaixo dos vossos pés a '
                'Satanás. A graça de nosso Senhor Jesus Cristo esteja '
                'convosco. Amém.',
          ),
          wordsA: ['inimizade', 'cabeça', 'calcanhar'],
          wordsB: ['graça', 'esmagará', 'pés'],
          answer: (1, 1),
          why: 'A promessa do Éden se cumpre: a cabeça do mal será esmagada.',
          wrong: 'Pé e calcanhar se parecem; pense no golpe prometido.',
          ask: const [
            'A vitória prometida desde o Éden',
            'Um castigo eterno para a mulher',
            'A paz conquistada pelo nosso esforço',
          ],
        ),
        _bridge(
          id: 'lab-wb-pro-2',
          prompt: 'O que o primeiro texto prefigura no segundo?',
          a: (
            'Êxodo 12:13',
            'O sangue será um sinal nas casas em que estiverdes; quando eu '
                'vir o sangue, passarei por vós, e não haverá entre vós praga '
                'destruidora, quando eu ferir a terra do Egito.',
          ),
          b: (
            '1 Coríntios 5:7',
            'Portanto, eliminem o velho fermento, para que vocês sejam uma '
                'nova massa, assim como realmente são, sem fermento. Pois '
                'Cristo, nosso Cordeiro pascal, foi oferecido em sacrifício '
                'por nós.',
          ),
          wordsA: ['sangue', 'sinal', 'casas'],
          wordsB: ['velho fermento', 'nova massa', 'Cordeiro pascal'],
          answer: (0, 2),
          why: 'O sangue que livrou as casas aponta para Cristo, o Cordeiro.',
          wrong: 'Pense no que livrou as casas naquela noite.',
          ask: const [
            'Cristo livra como o sangue livrou',
            'A Páscoa era só uma festa de Israel',
            'Basta evitar fermento para ser puro',
          ],
        ),
      ],
    };
    return [
      for (final j in raw)
        _LabItem(exercise: _build(j), source: 'exemplo · ${j['id']}'),
    ];
  }

  static Map<String, dynamic> _pairs({
    required String id,
    required String prompt,
    required List<(String, String)> pairs,
    required String done,
  }) => {
    'id': id,
    'type': 'connect',
    'prompt': prompt,
    'pairs': [
      for (final (l, r) in pairs) {'left': l, 'right': r},
    ],
    'feedbackCorrect': done,
    'feedbackWrong': {
      'default': 'Algum par não fecha. Os certos ficam; refaça os outros.',
    },
  };

  static List<_LabItem> pairs(TrailDifficulty mode) {
    final raw = switch (mode) {
      TrailDifficulty.semente => [
        _pairs(
          id: 'lab-pairs-sem-1',
          prompt: 'Ligue cada pessoa ao que o texto conta dela',
          pairs: const [
            ('Abraão', 'sai da sua terra'),
            ('Jacó', 'recebe o nome Israel'),
            ('José', 'é vendido pelos irmãos'),
          ],
          done: 'Três vidas, uma promessa passando de mão em mão.',
        ),
      ],
      TrailDifficulty.caminhada => [
        _pairs(
          id: 'lab-pairs-cam-1',
          prompt: 'Ligue cada pessoa ao que ela aprendeu',
          pairs: const [
            ('Abraão', 'confiar sem ver'),
            ('Jacó', 'lutar sem largar'),
            ('José', 'perdoar quem traiu'),
          ],
          done: 'Cada um aprende a fé de um jeito diferente.',
        ),
      ],
      TrailDifficulty.profundezas => [
        _pairs(
          id: 'lab-pairs-pro-1',
          prompt: 'Ligue cada cena ao que ela aponta',
          pairs: const [
            ('Abraão no monte', 'Deus provê o cordeiro'),
            ('Isaque poupado', 'o filho que volta vivo'),
            ('Jacó em Peniel', 'a bênção que muda o nome'),
            ('José no Egito', 'o mal virado em bem'),
          ],
          done: 'Gênesis já desenha o caminho do Evangelho.',
        ),
      ],
    };
    return [
      for (final j in raw)
        _LabItem(exercise: _build(j), source: 'exemplo · ${j['id']}'),
    ];
  }
}
