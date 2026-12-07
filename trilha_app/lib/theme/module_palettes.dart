import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Paletas de atmosfera por módulo — só para mapa/trilha ([GenesisModuleTheme]).
/// Não use em botões, nav ou chrome geral.
class ModuleSwatch {
  final Color nodeTop;
  final Color nodeBottom;

  const ModuleSwatch({required this.nodeTop, required this.nodeBottom});
}

class ModulePalettes {
  ModulePalettes._();

  static const creation = ModuleSwatch(
    nodeTop: Color(0xFF6D889D),
    nodeBottom: Color(0xFF17242F),
  );

  static const garden = ModuleSwatch(
    nodeTop: Color(0xFF639F96),
    nodeBottom: Color(0xFF193035),
  );

  static const afterEden = ModuleSwatch(
    nodeTop: Color(0xFF939BA7),
    nodeBottom: Color(0xFF2A313A),
  );

  static const abraham = ModuleSwatch(
    nodeTop: Color(0xFF7C96A6),
    nodeBottom: Color(0xFF232F37),
  );

  static const isaacJacob = ModuleSwatch(
    nodeTop: Color(0xFF6FA39A),
    nodeBottom: Color(0xFF193035),
  );

  static const joseph = ModuleSwatch(
    nodeTop: Color(0xFF949DAE),
    nodeBottom: Color(0xFF1D222B),
  );

  static const oppression = ModuleSwatch(
    nodeTop: Color(0xFF74808E),
    nodeBottom: Color(0xFF1D222B),
  );

  static const liberation = ModuleSwatch(
    nodeTop: Color(0xFF638E9F),
    nodeBottom: Color(0xFF192C35),
  );

  static const beginning = ModuleSwatch(
    nodeTop: Color(0xFFE6B8AA),
    nodeBottom: Color(0xFF754940),
  );

  static const teaching = ModuleSwatch(
    nodeTop: Color(0xFFDAC6B6),
    nodeBottom: Color(0xFF513E35),
  );

  static const cross = ModuleSwatch(
    nodeTop: AppColors.accent,
    nodeBottom: Color(0xFF4D3229),
  );

  static const church = ModuleSwatch(
    nodeTop: AppColors.accent,
    nodeBottom: Color(0xFF705E2F),
  );

  static const hope = ModuleSwatch(
    nodeTop: AppColors.ember,
    nodeBottom: Color(0xFF59372C),
  );

  static const atFallback = ModuleSwatch(
    nodeTop: AppColors.primaryLight,
    nodeBottom: AppColors.primaryDark,
  );

  static const ntFallback = ModuleSwatch(
    nodeTop: AppColors.clay,
    nodeBottom: AppColors.clayDeep,
  );
}
