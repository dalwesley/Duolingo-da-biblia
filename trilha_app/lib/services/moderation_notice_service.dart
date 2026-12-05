import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_language.dart';
import '../theme/app_theme.dart';
import '../widgets/anan_speech.dart';
import '../widgets/app_sheet.dart';
import '../widgets/cloud_mascot.dart';
import '../widgets/ui_primitives.dart';
import 'backend_service.dart';
import 'progress_service.dart';

/// Avisos da moderação para a própria pessoa (`users/{uid}/notices`, gravados
/// por functions/moderation.js): aviso da equipe e nome trocado. Mostra os
/// que ainda não foram vistos, um por vez, e marca `seenAt`.
///
/// Nome trocado: o app passa a usar o nome neutro, para o backup não
/// regravar o nome antigo (o servidor também desfaz isso).
class ModerationNoticeService {
  ModerationNoticeService._();
  static final instance = ModerationNoticeService._();

  /// Uma leitura por conta e sessão.
  String? _checkedFor;
  bool _busy = false;

  Future<void> showPending(BuildContext context) async {
    final backend = context.read<BackendService>();
    final uid = backend.uid;
    if (!backend.isActive || uid == null || _busy || _checkedFor == uid) {
      return;
    }
    _busy = true;
    try {
      final snap = await FirebaseFirestore.instance
          .collection('users/$uid/notices')
          .orderBy('createdAt')
          .limitToLast(50)
          .get();
      _checkedFor = uid;
      final pending = snap.docs.where((d) => d.data()['seenAt'] == null);
      for (final doc in pending) {
        if (!context.mounted) return;
        final data = doc.data();
        final kind = data['kind'];
        if (kind == 'rename') {
          final name = (data['name'] as String?)?.trim() ?? '';
          if (name.isEmpty) continue;
          // Marca visto antes de trocar: se a gravação falhar, a troca não
          // se repete na próxima abertura por cima de um nome novo.
          await doc.reference.update({'seenAt': FieldValue.serverTimestamp()});
          if (!context.mounted) return;
          await context.read<ProgressService>().setUserName(name);
          if (!context.mounted) return;
          await _show(
            context,
            title: context.l10n.noticeRenameTitle,
            body: context.l10n.noticeRenameBody(name),
          );
        } else if (kind == 'warning') {
          final message = (data['message'] as String?)?.trim() ?? '';
          if (message.isEmpty) continue;
          await _show(
            context,
            title: context.l10n.noticeWarningTitle,
            body: message,
          );
          await doc.reference.update({'seenAt': FieldValue.serverTimestamp()});
        }
      }
    } catch (e) {
      debugPrint('ModerationNoticeService: $e');
    } finally {
      _busy = false;
    }
  }

  Future<void> _show(
    BuildContext context, {
    required String title,
    required String body,
  }) {
    return showAppSheet<void>(
      context,
      useRootNavigator: true,
      builder: (ctx) => AppSheetPanel(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.md,
          AppSpace.md,
          AppSpace.md,
          AppSpace.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AnanSideSpeech(
              face: CloudFace.triste,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: AppTypography.title(
                      size: 18,
                      height: 1.15,
                      color: AnanSpeechBubble.ink,
                    ),
                  ),
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    body,
                    style: AppTypography.body(
                      size: 14,
                      color: AnanSpeechBubble.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            CopperCta(
              label: ctx.l10n.noticeOk,
              onTap: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }
}
