import 'package:flutter/material.dart';
import '../l10n/l10n_global.dart';
import '../theme/app_theme.dart';

enum DayPhase { morning, afternoon, evening, night }

/// Cores de céu por horário — só usadas por [DayPhaseHelper].
class _PhaseSky {
  static const morning = [
    Color(0xFFD3DEE7),
    Color(0xFFAABED2),
    Color(0xFF819EB9),
    Color(0xFF627F9C),
  ];
  static const afternoon = [
    Color(0xFF2E405A),
    Color(0xFF3E5675),
    Color(0xFF293B52),
    Color(0xFF151E2B),
  ];
  static const evening = [
    Color(0xFF171C23),
    Color(0xFF293445),
    Color(0xFF364458),
    Color(0xFF1C212A),
  ];
  static const night = [
    AppColors.night,
    AppColors.nightMid,
    Color(0xFF1C2638),
    Color(0xFF111723),
  ];

  static const morningScaffold = Color(0xFF8CA7BC);
  static const afternoonScaffold = Color(0xFF293B52);
  static const eveningScaffold = Color(0xFF232B37);
}

class DayPhaseHelper {
  static DayPhase current() => phaseAt(DateTime.now());

  static DayPhase phaseAt(DateTime time) {
    final h = time.hour;
    if (h >= 5 && h < 12) return DayPhase.morning;
    if (h >= 12 && h < 18) return DayPhase.afternoon;
    if (h >= 18 && h < 22) return DayPhase.evening;
    return DayPhase.night;
  }

  /// Saudação pelo horário do aparelho (independente do tema visual).
  static String greeting([DayPhase? phase]) {
    final l = L10n.current;
    return switch (phase ?? current()) {
      DayPhase.morning => l.homeGreetingMorning,
      DayPhase.afternoon => l.homeGreetingAfternoon,
      DayPhase.evening || DayPhase.night => l.homeGreetingEvening,
    };
  }

  /// Céus de prática — azul de arena, sem crepúsculo litúrgico.
  static LinearGradient backgroundGradient([DayPhase? phase]) {
    return switch (phase ?? current()) {
      DayPhase.morning => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: _PhaseSky.morning,
        stops: [0.0, 0.35, 0.7, 1.0],
      ),
      DayPhase.afternoon => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: _PhaseSky.afternoon,
        stops: [0.0, 0.35, 0.7, 1.0],
      ),
      DayPhase.evening => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: _PhaseSky.evening,
        stops: [0.0, 0.35, 0.7, 1.0],
      ),
      DayPhase.night => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: _PhaseSky.night,
        stops: [0.0, 0.35, 0.7, 1.0],
      ),
    };
  }

  static Color scaffoldBackground([DayPhase? phase]) {
    return switch (phase ?? current()) {
      DayPhase.morning => _PhaseSky.morningScaffold,
      DayPhase.afternoon => _PhaseSky.afternoonScaffold,
      DayPhase.evening => _PhaseSky.eveningScaffold,
      DayPhase.night => AppColors.night,
    };
  }
}
