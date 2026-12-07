import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/cinematic_icon.dart';

/// One glyph and one colour per product concept.
///
/// Screens must not pick their own icon for these concepts: use the getter
/// here so steps, Desafio, Plus and the rest look the same everywhere.
/// Mode glyphs live in [DifficultyVisuals.glyphFor].
class AppGlyphs {
  AppGlyphs._();

  /// Passos (steps reward / total). Not `path`: that is the Compreensão mode.
  static const steps = CinematicGlyph.sneaker;
  static const stepsColor = AppRoles.reward;

  /// Sequência de dias.
  static const streak = CinematicGlyph.flame;
  static const streakColor = AppRoles.streak;

  /// Fornalha (Esh, pillar of fire). Shares the flame with streak; the
  /// accent tells them apart.
  static const fornalha = CinematicGlyph.flame;

  /// Fornalha "hot" blue (Esh blue).
  static const fornalhaHotColor = Color(0xFF6E9BFF);

  /// Desafio (peer challenge).
  static const desafio = CinematicGlyph.sword;
  static const desafioColor = AppRoles.duel;

  /// Peregrino+ only. The crown belongs to Travessia, perfect score and rank.
  static const plus = CinematicGlyph.plus;

  /// Travessia (boss scene), perfect score, rank #1.
  static const travessia = CinematicGlyph.crown;

  /// Lâmpadas.
  static const lamp = CinematicGlyph.lamp;
  static const lampColor = AppRoles.lamp;

  /// Dismiss a sheet/screen. Not for destructive actions.
  static const close = CinematicGlyph.close;

  /// Wrong answer / failed.
  static const wrong = CinematicGlyph.wrong;

  /// Done / correct / selected.
  static const check = CinematicGlyph.check;

  static const lock = CinematicGlyph.lock;
  static const settings = CinematicGlyph.tune;
  static const expand = CinematicGlyph.chevron;

  /// Generic add (+). Never [plus], which is the Peregrino+ mark.
  static const add = CinematicGlyph.add;
  static const forward = CinematicGlyph.forward;
  static const back = CinematicGlyph.back;
  static const info = CinematicGlyph.alert;
  static const share = CinematicGlyph.share;
  static const bible = CinematicGlyph.book;
  static const group = CinematicGlyph.people;

  /// Destructive row (delete account etc).
  static const danger = CinematicGlyph.alert;

  static const Color dangerColor = AppRoles.error;
}
