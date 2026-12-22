import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'l10n/app_language.dart';
import 'data/season_walk_routes.dart';
import 'l10n/bible_intro_overlay.dart';
import 'l10n/content_overlay.dart';
import 'l10n/l10n_global.dart';
import 'l10n/question_overlay.dart';
import 'l10n/study_overlay.dart';
import 'screens/lesson_screen.dart';
import 'screens/splash_screen.dart';
import 'services/backend_service.dart';
import 'services/companion_service.dart';
import 'services/content_catalog_service.dart';
import 'services/corner_service.dart';
import 'services/league_service.dart';
import 'services/home_widget_service.dart';
import 'services/invite_deep_link_service.dart';
import 'services/install_referrer_service.dart';
import 'services/family_service.dart';
import 'services/moderation_service.dart';
import 'services/notification_service.dart';
import 'services/progress_service.dart';
import 'services/recognition_service.dart';
import 'services/remote_config_service.dart';
import 'services/room_service.dart';
import 'services/sound_service.dart';
import 'services/subscription_service.dart';
import 'services/sync_service.dart';
import 'theme/app_theme.dart';
import 'utils/appearance.dart';
import 'utils/boot_clock.dart';
import 'utils/day_phase.dart';
import 'utils/leave_to_login.dart';

void main() {
  BootClock.start();
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );

  try {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  } catch (_) {}

  runApp(const TrilhaApp());

  // Não bloqueia o 1º frame (splash). Som, avisos e widget podem subir atrás.
  unawaited(SoundService.instance.init());
  unawaited(NotificationService.instance.init());
  unawaited(HomeWidgetService.init());
  // Depois dos links: o código que veio pela Play Store (Install Referrer)
  // não passa por cima de um link aberto agora.
  unawaited(
    InviteDeepLinkService.instance.init().then(
      (_) => InstallReferrerService.readOnce(),
    ),
  );
  unawaited(ContentCatalogService.instance.ensureLoaded());
  unawaited(SeasonWalkRoutes.instance.loadCache());
  unawaited(ContentOverlay.instance.ensureLoaded());
  unawaited(BibleIntroOverlay.instance.ensureLoaded());
  unawaited(QuestionOverlay.instance.ensureLoaded());
  unawaited(StudyOverlay.instance.ensureLoaded());
}

/// Conta excluída noutro aparelho: zera o resto da sessão e volta ao
/// login, como o sair da conta (o contexto é o do Navigator da raiz, abaixo
/// dos providers).
Future<void> _leaveGoneAccount() async {
  final navigator = appNavigatorKey.currentState;
  final context = appNavigatorKey.currentContext;
  if (navigator == null || context == null || !context.mounted) return;
  await leaveToLogin(context, navigator: navigator);
}

class TrilhaApp extends StatelessWidget {
  const TrilhaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProgressService()..load()),
        ChangeNotifierProvider(create: (_) => SyncService()..init()),
        ChangeNotifierProvider(create: (_) => LeagueService()..init()),
        ChangeNotifierProvider(
          create: (_) => BackendService()
            ..onAccountGone = _leaveGoneAccount
            ..init(),
        ),
        ChangeNotifierProxyProvider<BackendService, SubscriptionService>(
          create: (_) => SubscriptionService()..init(),
          update: (_, backend, previous) {
            final sub = previous ?? SubscriptionService();
            NotificationService.instance.plusOpen = () => sub.plusFeaturesOpen;
            // O selo na Caravana é gravado pelo webhook do RevenueCat;
            // o app só liga a conta à loja.
            unawaited(sub.bindUid(backend.uid));
            return sub;
          },
        ),
        // Casal e Família: o plano desta conta, ao vivo (functions/family.js).
        ChangeNotifierProxyProvider<BackendService, FamilyService>(
          create: (_) => FamilyService.instance,
          update: (_, backend, previous) {
            final family = previous ?? FamilyService.instance;
            family.bind(backend.isActive ? backend.uid : null);
            return family;
          },
        ),
        ChangeNotifierProvider.value(value: RemoteConfigService.instance),
        ChangeNotifierProxyProvider<BackendService, ModerationService>(
          create: (_) => ModerationService.instance,
          update: (_, backend, moderation) {
            final m = moderation ?? ModerationService.instance;
            unawaited(m.syncBinding(backend));
            return m;
          },
        ),
        ChangeNotifierProxyProvider<BackendService, RoomService>(
          create: (ctx) => RoomService(ctx.read<BackendService>())..init(),
          update: (_, backend, previous) {
            final room = previous ?? RoomService(backend);
            // Outra conta entrou: o grupo salvo era da anterior.
            final switched = room.syncOwner();
            room.ensureInviteListener();
            if (!switched && backend.isActive && !room.hasRoom) {
              room.syncIfNeeded();
            }
            return room;
          },
        ),
        ChangeNotifierProxyProvider2<
          BackendService,
          SubscriptionService,
          CompanionService
        >(
          create: (ctx) => CompanionService(
            ctx.read<BackendService>(),
            ctx.read<SubscriptionService>(),
          )..init(),
          update: (_, backend, subscription, previous) {
            final companions =
                previous ?? CompanionService(backend, subscription);
            // Convite direto (chamar pelo nome) chega ao vivo.
            companions.ensureInviteListener();
            // Só refresca quando a sessão fica ativa (não a cada saveNow).
            if (backend.isActive && !companions.cloudSynced) {
              companions.refresh();
            }
            if (!backend.isActive) {
              companions.markCloudUnsynced();
            }
            return companions;
          },
        ),
        ChangeNotifierProxyProvider<BackendService, RecognitionService>(
          // O update roda logo após o create — é ele quem liga a sessão.
          create: (ctx) => RecognitionService(ctx.read<BackendService>()),
          update: (_, backend, previous) {
            final recognitions = previous ?? RecognitionService(backend);
            unawaited(recognitions.syncBinding());
            return recognitions;
          },
        ),
        ChangeNotifierProxyProvider<BackendService, CornerService>(
          create: (ctx) => CornerService(ctx.read<BackendService>())..init(),
          update: (_, backend, previous) {
            final corners = previous ?? CornerService(backend);
            if (backend.isActive && !corners.cloudSynced) {
              corners.refresh();
            }
            if (!backend.isActive) {
              corners.markCloudUnsynced();
            }
            return corners;
          },
        ),
      ],
      child: Builder(
        builder: (context) {
          final fontScale = context.select(
            (ProgressService p) => p.settings.fontScale,
          );
          final sound = context.select((ProgressService p) => p.settings.sound);
          final language = context.select(
            (ProgressService p) => p.settings.language,
          );
          final appearanceMode = context.select(
            (ProgressService p) => p.settings.appearanceMode,
          );
          final appearance = AppearanceStyle.resolve(appearanceMode);
          SoundService.instance.setEnabled(sound);
          return MaterialApp(
            navigatorKey: appNavigatorKey,
            title: 'Stway',
            debugShowCheckedModeBanner: false,
            locale: language.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: AppTheme.forStyle(appearance),
            builder: (context, child) {
              L10n.setLocale(Localizations.localeOf(context));
              // Fundo estável atrás das rotas — evita flash do window nativo.
              // Appearance acima do Navigator: sheets e diálogos não ficam
              // abaixo das telas e cairiam no fallback do relógio.
              return Appearance(
                style: appearance,
                mode: appearanceMode,
                child: ColoredBox(
                  color: DayPhaseHelper.scaffoldBackground(appearance.phase),
                  child: MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      textScaler: TextScaler.linear(
                        fontScale.clamp(0.85, 1.35),
                      ),
                    ),
                    child: child ?? const SizedBox.shrink(),
                  ),
                ),
              );
            },
            home: const SplashScreen(),
            onGenerateRoute: (settings) {
              if (settings.name == '/lesson') {
                final slug = settings.arguments as String;
                return MaterialPageRoute(
                  builder: (_) => LessonScreen(missionSlug: slug),
                );
              }
              return null;
            },
          );
        },
      ),
    );
  }
}
