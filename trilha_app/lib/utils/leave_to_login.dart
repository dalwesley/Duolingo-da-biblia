import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../screens/login_screen.dart';
import '../services/companion_service.dart';
import '../services/corner_service.dart';
import '../services/league_service.dart';
import '../services/medal_engagement_service.dart';
import '../services/progress_service.dart';
import '../services/room_service.dart';
import '../services/scene_checkpoint_service.dart';
import '../theme/app_motion.dart';

/// Navegador da raiz do app: a volta ao login quando a conta some noutro
/// aparelho ([BackendService.onAccountGone]) não tem tela à mão.
final appNavigatorKey = GlobalKey<NavigatorState>();

/// Volta à tela de entrar sem herdar nada da conta que saiu (sair, excluir
/// ou conta excluída noutro aparelho). [navigator]: o da raiz, quando
/// [context] é o do próprio Navigator.
Future<void> leaveToLogin(
  BuildContext context, {
  NavigatorState? navigator,
}) async {
  final progress = context.read<ProgressService>();
  // O reset zera capítulos e dispara a checagem de medalhas.
  // Sem isso, a folha de conquista abre na tela de entrar.
  MedalEngagementService.instance.cancelPending();
  ScaffoldMessenger.maybeOf(context)?.clearSnackBars();
  await progress.resetMemoryToDefaults();
  if (!context.mounted) return;
  await context.read<LeagueService>().resetForLogout();
  // Limpa códigos locais de companhia/sala (evita herdar na próxima conta).
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('companionCodes');
  await prefs.remove('activeRoomCode');
  if (!context.mounted) return;
  // Grupo, dupla e Desafio abertos na memória eram da conta que saiu: o
  // save da próxima gravaria o membro dela no grupo da anterior.
  await context.read<RoomService>().resetForLogout();
  if (!context.mounted) return;
  context.read<CompanionService>().resetForLogout();
  if (!context.mounted) return;
  context.read<CornerService>().markCloudUnsynced();
  // Cena parada no meio é da conta que saiu.
  await SceneCheckpointService.instance.clearAll();
  if (!context.mounted) return;
  MedalEngagementService.instance.cancelPending();
  ScaffoldMessenger.maybeOf(context)?.clearSnackBars();
  (navigator ?? Navigator.of(context, rootNavigator: true)).pushAndRemoveUntil(
    PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) =>
          const LoginScreen(),
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          FadeTransition(opacity: animation, child: child),
      transitionDuration: AppMotion.gentle,
    ),
    (route) => false,
  );
}
