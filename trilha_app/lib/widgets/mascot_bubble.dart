import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'anan_speech.dart';
import 'cloud_mascot.dart';

/// Recado curto do Anan (celebração): o mesmo balão do resto do app
/// ([AnanSpeech]), com a nuvem menor — a cena já tem o palco grande.
class MascotBubble extends StatelessWidget {
  final String message;
  final CloudFace face;

  /// Falso quando o Anan já está na tela (ex.: a nuvem grande da festa):
  /// só o balão, sem ponta, para não haver dois Anans.
  final bool showFace;

  const MascotBubble({
    super.key,
    required this.message,
    this.face = CloudFace.sucesso,
    this.showFace = true,
  });

  static const _padding = EdgeInsets.symmetric(horizontal: 16, vertical: 14);

  @override
  Widget build(BuildContext context) {
    final text = Text(
      message,
      textAlign: TextAlign.center,
      style: AppTypography.body(
        size: 14,
        weight: FontWeight.w700,
        height: 1.35,
        color: AnanSpeechBubble.ink,
      ),
    );
    if (!showFace) {
      return AnanSpeechBubble(
        padding: _padding,
        tail: AnanTail.none,
        child: text,
      );
    }
    return AnanSpeech(face: face, ananSize: 64, padding: _padding, child: text);
  }
}
