import 'package:flutter_test/flutter_test.dart';
import 'package:trilha_app/data/scene_hook_index.dart';
import 'package:trilha_app/models/trail.dart';
import 'package:trilha_app/services/bible_service.dart';

SceneHook _hook({
  required String slug,
  required String trail,
  int? start,
  int? end,
  bool boss = false,
  bool chapterTrail = false,
  int trailOrder = 0,
  int catalogOrder = 0,
}) {
  return SceneHook(
    slug: slug,
    title: slug,
    insight: '',
    refText: 'Gênesis 1',
    trailSlug: trail,
    bookIndex: 0,
    chapter: 1,
    verseStart: start,
    verseEnd: end ?? start,
    boss: boss,
    chapterTrail: chapterTrail,
    trailOrder: trailOrder,
    catalogOrder: catalogOrder,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final hooks = [
    _hook(
      slug: 'gen-01',
      trail: 'genesis-1-11',
      start: 1,
      end: 2,
      trailOrder: 0,
      catalogOrder: 0,
    ),
    _hook(
      slug: 'gen-02',
      trail: 'genesis-1-11',
      start: 3,
      end: 25,
      trailOrder: 1,
      catalogOrder: 1,
    ),
    _hook(
      slug: 'gen-03',
      trail: 'genesis-1-11',
      start: 26,
      end: 27,
      trailOrder: 2,
      catalogOrder: 2,
    ),
    _hook(
      slug: 'gen-boss',
      trail: 'genesis-1-11',
      boss: true,
      trailOrder: 4,
      catalogOrder: 3,
    ),
    _hook(
      slug: 'gnc-01',
      trail: 'genesis-cap',
      start: 26,
      end: 31,
      chapterTrail: true,
      trailOrder: 0,
      catalogOrder: 4,
    ),
  ];

  bool open(String _) => false;

  test('verse picks the tightest open scene on the trail being walked', () {
    expect(
      SceneHookIndex.chooseVerse(
        hooks,
        1,
        done: open,
        trailSlug: 'genesis-1-11',
      )?.slug,
      'gen-01',
    );
    expect(
      SceneHookIndex.chooseVerse(
        hooks,
        26,
        done: open,
        trailSlug: 'genesis-cap',
      )?.slug,
      'gnc-01',
    );
    expect(
      SceneHookIndex.chooseVerse(
        hooks,
        26,
        done: open,
        trailSlug: 'outra',
      )?.slug,
      'gen-03',
    );
  });

  test('a finished scene stays out of the verse hook', () {
    expect(
      SceneHookIndex.chooseVerse(
        hooks,
        1,
        done: (slug) => slug == 'gen-01',
        trailSlug: 'genesis-1-11',
      ),
      isNull,
    );
  });

  test('chapter card follows trail order, then the thematic lesson', () {
    final onTrail = SceneHookIndex.chooseChapter(
      hooks,
      done: (slug) => slug == 'gen-01',
      trailSlug: 'genesis-1-11',
    );
    expect(onTrail?.hook.slug, 'gen-02');
    expect(onTrail?.more, 3);

    final fallback = SceneHookIndex.chooseChapter(
      hooks,
      done: open,
      trailSlug: 'rute',
    );
    expect(fallback?.hook.slug, 'gen-01');
    expect(fallback?.more, 4);

    expect(
      SceneHookIndex.chooseChapter(
        hooks,
        done: (slug) => slug != 'gen-boss',
        trailSlug: 'rute',
      )?.hook.slug,
      'gen-boss',
    );
  });

  test('hookRef lands on a verse only inside one chapter', () async {
    await BibleService.instance.setTranslation('jfaal');
    final one = await placeSceneHook('Gênesis 1:1–2');
    expect(one?.bookIndex, 0);
    expect(one?.chapter, 1);
    expect(one?.verseStart, 1);
    expect(one?.verseEnd, 2);

    final single = await placeSceneHook('Gênesis 1:26');
    expect(single?.verseStart, 26);
    expect(single?.verseEnd, 26);

    final across = await placeSceneHook('Gênesis 1:1–2:3');
    expect(across?.chapter, 1);
    expect(across?.marksVerse, isFalse);

    final chapters = await placeSceneHook('Gênesis 2–3');
    expect(chapters?.chapter, 2);
    expect(chapters?.marksVerse, isFalse);

    final multi = await placeSceneHook('Gênesis 6:5–9; 9:12–13');
    expect(multi?.chapter, 6);
    expect(multi?.marksVerse, isFalse);

    final samuel = await placeSceneHook('1 Samuel 16:7');
    final book = await BibleService.instance.resolve(
      '1 Samuel 1',
      translationId: BibleService.palcoTranslationId,
    );
    expect(samuel?.bookIndex, book?.bookIndex);
    expect(samuel?.chapter, 16);
    expect(samuel?.verseStart, 7);

    expect(await placeSceneHook('Contexto'), isNull);
    expect(await placeSceneHook(''), isNull);
  });

  test(
    'fromTrails skips a coming-soon trail and a scene already seen',
    () async {
      await BibleService.instance.setTranslation('jfaal');
      Mission scene(String slug) => Mission(
        slug: slug,
        title: slug,
        intro: '',
        type: 'lesson',
        questions: const [],
        hookRef: 'Gênesis 1:1–2',
        centralInsight: 'Deus é o centro',
      );
      final index = await SceneHookIndex.fromTrails([
        Trail(
          slug: 'breve',
          title: 'Breve',
          description: '',
          icon: 'x',
          order: 0,
          comingSoon: true,
          color: '#000',
          modules: [
            TrailModule(title: 'M', icon: 'x', missions: [scene('escondida')]),
          ],
        ),
        Trail(
          slug: 'genesis-1-11',
          title: 'Gênesis 1–11',
          description: '',
          icon: 'x',
          order: 1,
          comingSoon: false,
          color: '#000',
          modules: [
            TrailModule(
              title: 'M',
              icon: 'x',
              missions: [scene('gen-01'), scene('gen-01')],
            ),
          ],
        ),
      ]);
      final placed = index.of(0, 1);
      expect(placed.map((h) => h.slug), ['gen-01']);
      expect(placed.single.tease, 'Deus é o centro');
      expect(
        index.pickVerse(0, 1, 1, done: open, trailSlug: 'genesis-1-11')?.slug,
        'gen-01',
      );
    },
  );
}
