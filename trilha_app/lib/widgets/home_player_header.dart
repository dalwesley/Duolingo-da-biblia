import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/backend_service.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import 'immersive_background.dart';
import 'name_prompt_sheet.dart';
import '../utils/appearance.dart';
import '../utils/day_phase.dart';
import 'act_feel.dart';
import 'cinematic_icon.dart';
import 'streak_week.dart';
import 'ui_primitives.dart';
import 'user_avatar.dart';
import '../l10n/app_language.dart';

/// Saudação do dia — cartão de jogador: identidade + pulso + semana.
///
/// Lâmpadas ficam na cena e a meta do dia fica no herói. Aqui: sequência e
/// gelo na linha da saudação, e a semana embaixo.
/// O CTA da missão vive só no hero — o header não duplica o toque.
class HomePlayerHeader extends StatelessWidget {
  final VoidCallback? onProfileTap;

  /// Mantido por compatibilidade: o pulso não abre mais a missão
  /// (duplicava o CTA do hero).
  final VoidCallback? onTapMission;

  const HomePlayerHeader({super.key, this.onProfileTap, this.onTapMission});

  @override
  Widget build(BuildContext context) {
    // Só os campos do cabeçalho: cada resposta notifica o serviço inteiro.
    final p = context.select(
      (ProgressService p) => (
        streak: p.streakNow,
        dayDone: p.daySceneDone,
        userName: p.userName,
        freezeUsed: p.streakFreezeUsedThisWeek,
        freezeAvailable: p.streakFreezeAvailable,
        portraitStyle: p.settings.portraitStyle,
      ),
    );
    final b = context.select(
      (BackendService b) => (photoUrl: b.userPhotoUrl, uid: b.uid),
    );
    final a = Appearance.of(context);
    final dayDone = p.dayDone;
    final l10n = context.l10n;
    // Nome provisório ("Aprendiz") não é nome: a saudação convida a pôr um.
    final noName = ProgressService.isPlaceholderUserName(p.userName);
    final name = noName
        ? l10n.homeDefaultName
        : p.userName.trim().split(' ').first;
    final freezeUsed = p.freezeUsed;
    // Gelo gasto na semana mostra 0: "1" apagado se lia como "tenho 1".
    final freezeCount = p.freezeAvailable && !freezeUsed ? 1 : 0;
    // Ouro aqui é recompensa: só com a cena do dia feita. Até lá a borda é
    // neutra — quem chama (ouro) e quem avisa (risco) é o herói, sozinho.
    final won = dayDone
        ? AppMetrics.accentBorder(alpha: 0.7, color: AppRoles.reward)
        : null;

    return GlassCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      borderColor: won,
      tint: won,
      glow: dayDone ? 0.45 : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  button: onProfileTap != null,
                  label: onProfileTap != null
                      ? l10n.homeOpenProfile(name)
                      : null,
                  child: GestureDetector(
                    onTap: () {
                      if (onProfileTap == null) return;
                      ActHaptics.tap();
                      onProfileTap!();
                    },
                    behavior: HitTestBehavior.opaque,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 44),
                      child: Row(
                        children: [
                          UserAvatar(
                            name: p.userName,
                            photoUrl: b.photoUrl,
                            seed: b.uid,
                            style: p.portraitStyle,
                            radius: AppMetrics.avatarMd,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  DayPhaseHelper.greeting(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.body(
                                    size: 12,
                                    weight: FontWeight.w600,
                                    color: a.textSecondary,
                                    height: 1.0,
                                  ),
                                ),
                                if (noName)
                                  _AddNameLink(label: l10n.homeAddName)
                                else
                                  Text(
                                    name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.display(
                                      size: 18,
                                      color: a.text,
                                      height: 1.0,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              // Pulso na altura da saudação — sem toque (o CTA é o hero).
              // A semana abaixo só mostra sete dias; o número é a sequência.
              MergeSemantics(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PulseStat(
                      glyph: CinematicGlyph.flame,
                      accent: AppRoles.streak,
                      value: l10n.commonDays(p.streak),
                    ),
                    const SizedBox(width: AppSpace.md),
                    // Só o floco e o número: a palavra tomava o lugar do
                    // nome em tela estreita. O leitor de tela ouve inteiro.
                    Semantics(
                      label: freezeUsed
                          ? l10n.homeStatFreezeUsed
                          : '$freezeCount ${l10n.homeStatFreeze}',
                      excludeSemantics: true,
                      child: PulseStat(
                        glyph: CinematicGlyph.frost,
                        accent: freezeUsed ? a.textFaint : a.chrome,
                        value: '$freezeCount',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const StreakWeek(orbSize: 28),
        ],
      ),
    );
  }
}

/// No lugar do nome provisório: convite discreto que abre a folha do nome.
/// O toque fica só aqui; o resto da saudação continua abrindo o perfil.
class _AddNameLink extends StatelessWidget {
  final String label;

  const _AddNameLink({required this.label});

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          ActHaptics.tap();
          showNamePromptSheet(context);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.display(
                    size: 18,
                    color: a.textSecondary,
                    height: 1.1,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              CinematicIcon(
                glyph: CinematicGlyph.pencil,
                size: AppMetrics.iconSm,
                accent: a.textSecondary,
                glowing: false,
                framed: false,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Um número do pulso (sequência, meta, gelo) — Home e perfil usam o mesmo.
class PulseStat extends StatelessWidget {
  final CinematicGlyph glyph;
  final Color accent;
  final String value;
  final String? hint;
  final Color? hintColor;

  const PulseStat({
    super.key,
    required this.glyph,
    required this.accent,
    required this.value,
    this.hint,
    this.hintColor,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CinematicIcon(
          glyph: glyph,
          size: AppMetrics.iconSm,
          accent: accent,
          glowing: false,
          framed: false,
        ),
        const SizedBox(width: 4),
        Text(
          value,
          style: AppTypography.title(
            size: 12,
            weight: FontWeight.w900,
            color: a.text,
          ),
        ),
        if (hint != null) ...[
          const SizedBox(width: 4),
          Text(
            hint!,
            style: AppTypography.body(
              size: 12,
              weight: FontWeight.w600,
              color: hintColor ?? a.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
