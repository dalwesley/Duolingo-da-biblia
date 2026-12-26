import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../l10n/app_language.dart';
import '../services/invite_deep_link_service.dart';
import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'app_sheet.dart';
import 'cinematic_icon.dart';
import 'invite_qr_sheet.dart' show inviteCodeStyle;
import 'ui_primitives.dart';

/// Sheet para aceitar convite: colar código (clipboard), digitar ou escanear QR.
///
/// [extract] lê o código de um texto (link, mensagem colada); o padrão é o
/// da companhia. [subtitle] troca a frase; [ctaLabel], o botão; [scan] false
/// esconde o QR; [maxLength] null aceita a mensagem inteira colada.
Future<String?> showAcceptInviteSheet(
  BuildContext context, {
  String? initialCode,
  String? subtitle,
  String? ctaLabel,
  int? maxLength = 8,
  String? Function(String?) extract =
      InviteDeepLinkService.extractCompanionCode,
  bool scan = true,
}) {
  return showAppSheet<String>(
    context,
    builder: (ctx) => _AcceptInviteSheet(
      initialCode: initialCode,
      subtitle: subtitle,
      ctaLabel: ctaLabel,
      maxLength: maxLength,
      extract: extract,
      scan: scan,
    ),
  );
}

/// Código aparece sempre em maiúsculas, digitado ou colado. Texto com link
/// fica como veio: o caminho do link diferencia maiúsculas.
class _UpperCaseCode extends TextInputFormatter {
  const _UpperCaseCode();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.contains('/')) return newValue;
    final upper = newValue.text.toUpperCase();
    // "ß" vira "SS": tamanho diferente deixaria o cursor fora do lugar.
    if (upper.length != newValue.text.length) return newValue;
    return newValue.copyWith(text: upper);
  }
}

class _AcceptInviteSheet extends StatefulWidget {
  final String? initialCode;
  final String? subtitle;
  final String? ctaLabel;
  final int? maxLength;
  final String? Function(String?) extract;
  final bool scan;

  const _AcceptInviteSheet({
    this.initialCode,
    this.subtitle,
    this.ctaLabel,
    this.maxLength,
    required this.extract,
    required this.scan,
  });

  @override
  State<_AcceptInviteSheet> createState() => _AcceptInviteSheetState();
}

class _AcceptInviteSheetState extends State<_AcceptInviteSheet> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    final seed = widget.extract(widget.initialCode);
    if (seed != null) {
      _controller.text = seed;
    } else {
      _tryClipboard();
    }
  }

  Future<void> _tryClipboard() async {
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      final code = _extract(data?.text);
      if (!mounted || code == null || _controller.text.isNotEmpty) return;
      setState(() => _controller.text = code);
    } catch (_) {}
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Texto colado pode trazer link torto (`%FF`): não derruba a folha.
  String? _extract(String? raw) {
    try {
      return widget.extract(raw);
    } catch (_) {
      return null;
    }
  }

  /// Mensagem colada no campo: fica só o código. Quem digita letra a letra
  /// não passa por aqui (código não tem espaço).
  void _onChanged(String text) {
    if (!text.trim().contains(RegExp(r'\s'))) return;
    final code = _extract(text);
    if (code == null || code == text) return;
    _controller.value = TextEditingValue(
      text: code,
      selection: TextSelection.collapsed(offset: code.length),
    );
  }

  void _submit([String? raw]) {
    final code =
        _extract(raw ?? _controller.text) ??
        (raw ?? _controller.text).trim().toUpperCase();
    if (code.isEmpty) return;
    Navigator.pop(context, code);
  }

  Future<void> _scanQr() async {
    final code = await Navigator.of(
      context,
    ).push<String>(MaterialPageRoute(builder: (_) => const _QrScanPage()));
    if (!mounted || code == null || code.isEmpty) return;
    _submit(code);
  }

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    return AppSheetPanel(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.xxl,
        AppSpace.md,
        AppSpace.xxl,
        AppSpace.screen,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSheetHeader(
            title: context.l10n.inviteHaveCodeTitle,
            subtitle: widget.subtitle ?? context.l10n.inviteHaveCodeSubtitle,
            center: true,
          ),
          const SizedBox(height: AppSpace.screen),
          TextField(
            controller: _controller,
            autofocus: _controller.text.isEmpty,
            textCapitalization: TextCapitalization.characters,
            textAlign: TextAlign.center,
            maxLength: widget.maxLength,
            inputFormatters: const [_UpperCaseCode()],
            onChanged: _onChanged,
            style: inviteCodeStyle(a),
            decoration: InputDecoration(
              counterText: '',
              hintText: context.l10n.inviteCodeHint,
              hintStyle: inviteCodeStyle(
                a,
              ).copyWith(color: a.textFaint, fontWeight: FontWeight.w700),
              filled: true,
              fillColor: a.insetFill,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadii.md),
                borderSide: BorderSide(color: a.insetBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadii.md),
                borderSide: BorderSide(color: a.insetBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadii.md),
                borderSide: BorderSide(
                  color: a.selected.withValues(alpha: 0.4),
                ),
              ),
            ),
            onSubmitted: _submit,
          ),
          if (widget.scan) ...[
            const SizedBox(height: AppSpace.md),
            GhostCta(
              label: context.l10n.inviteScanQr,
              onTap: _scanQr,
              leading: CinematicGlyph.qr,
              expanded: true,
            ),
          ],
          const SizedBox(height: AppSpace.md),
          CopperCta(
            label: widget.ctaLabel ?? context.l10n.inviteJoinCta,
            onTap: () => _submit(),
            trailing: null,
            dense: true,
          ),
        ],
      ),
    );
  }
}

class _QrScanPage extends StatefulWidget {
  const _QrScanPage();

  @override
  State<_QrScanPage> createState() => _QrScanPageState();
}

class _QrScanPageState extends State<_QrScanPage> {
  final _scanner = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
  );
  bool _handled = false;

  @override
  void dispose() {
    _scanner.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue?.trim();
      if (raw == null || raw.isEmpty) continue;
      final code = InviteDeepLinkService.extractCompanionCode(raw);
      if (code == null) continue;
      _handled = true;
      Navigator.pop(context, code);
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Câmera: tela sempre escura, tinta fixa clara (não segue o tema).
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: AppColors.night,
        foregroundColor: AppColors.textOnDark,
        title: Text(
          context.l10n.inviteScanQr,
          style: AppTypography.title(size: 18, color: AppColors.textOnDark),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(controller: _scanner, onDetect: _onDetect),
          Center(
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadii.lg),
                border: Border.all(color: AppRoles.chrome, width: 2),
              ),
            ),
          ),
          Positioned(
            left: AppSpace.xxl,
            right: AppSpace.xxl,
            bottom: 48 + MediaQuery.viewPaddingOf(context).bottom,
            child: Text(
              context.l10n.inviteScanHint,
              textAlign: TextAlign.center,
              style: AppTypography.body(
                color: AppColors.textOnDark.withValues(alpha: 0.78),
                weight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
