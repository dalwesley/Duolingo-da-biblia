import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../data/question_bank.dart';
import '../data/trail_repository.dart';
import '../l10n/app_language.dart';
import '../models/trail.dart';
import '../services/content_catalog_service.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import '../utils/layout_utils.dart';
import '../utils/day_phase.dart';
import '../widgets/cinematic_icon.dart';
import '../widgets/immersive_background.dart';
import '../widgets/top_bar.dart';
import '../widgets/cloud_mascot.dart';
import '../widgets/ui_primitives.dart';
import 'lesson_screen.dart';

/// Prática de erros — revisão das perguntas erradas (estilo Practice do Duolingo).
class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  bool _loading = true;
  Mission? _mission;
  List<String> _ids = [];

  @override
  void initState() {
    super.initState();
    _build();
  }

  Future<void> _build() async {
    final progress = context.read<ProgressService>();
    final ids = progress.mistakeQuestionIds.reversed.take(6).toList();
    // Sem rede, segue com o que já está no aparelho: a tela não fica
    // girando para sempre.
    try {
      await QuestionBank.instance.ensureLoaded();
      final missing = ids.where((id) => QuestionBank.instance.byId(id) == null);
      if (missing.isNotEmpty) {
        final trails = await TrailRepository().getTrails();
        final slugs = <String>{};
        for (final id in missing) {
          for (final t in trails) {
            if (id.startsWith('${t.slug}-')) slugs.add(t.slug);
          }
        }
        for (final slug in slugs) {
          await ContentCatalogService.instance.ensureTrailBank(slug);
        }
      }
    } catch (e) {
      debugPrint('Prática dos erros: carga incompleta $e');
    }
    final questions = <Question>[];
    for (final id in ids) {
      final bq = QuestionBank.instance.byId(id);
      if (bq != null) questions.add(bq.toQuestion(shuffleOptions: true));
    }
    if (!mounted) return;
    // Revisar erros paga +10 × o modo da trilha de cada pergunta.
    progress.beginMistakeReview(ids);
    setState(() {
      _loading = false;
      _ids = ids;
      if (questions.isNotEmpty) {
        _mission = Mission(
          slug: 'practice-mistakes',
          title: context.l10n.practiceTitle,
          intro: context.l10n.practiceIntro,
          type: 'lesson',
          questions: questions,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final mode = context.select(
      (ProgressService p) => p.settings.appearanceMode,
    );
    final appearance = AppearanceStyle.resolve(mode);

    if (_loading) {
      return Scaffold(
        backgroundColor: DayPhaseHelper.scaffoldBackground(appearance.phase),
        body: ImmersiveBackground(
          appearance: appearance,
          child: const AppSpinner(),
        ),
      );
    }

    if (_mission == null) {
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: appearance.systemOverlay,
        child: Appearance(
          mode: mode,
          style: appearance,
          child: Scaffold(
            backgroundColor: DayPhaseHelper.scaffoldBackground(
              appearance.phase,
            ),
            body: ImmersiveBackground(
              appearance: appearance,
              frameChild: false,
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppSpace.screen,
                      MediaQuery.viewPaddingOf(context).top + AppSpace.sm,
                      AppSpace.screen,
                      0,
                    ),
                    child: TopBar(
                      inline: true,
                      immersive: true,
                      dark: true,
                      title: context.l10n.practiceTitle,
                      subtitle: context.l10n.practiceSubtitle,
                      onBack: () => Navigator.pop(context),
                      leadingGlyph: CinematicGlyph.refresh,
                    ),
                  ),
                  Expanded(
                    child: ContentFrame(
                      child: Center(
                        child: EmptyState(
                          face: CloudFace.feliz,
                          title: context.l10n.practiceEmptyTitle,
                          body: context.l10n.practiceEmptyBody,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return LessonScreen(
      missionSlug: 'practice-mistakes',
      practiceMode: true,
      missionOverride: _mission,
      questionIdsOverride: _ids,
    );
  }
}
