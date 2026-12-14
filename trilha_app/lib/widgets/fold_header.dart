import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/appearance.dart';
import 'act_feel.dart';
import 'ui_primitives.dart';

/// Header of a list/section that folds open or closed on tap: card title
/// ([CardHeader] stroke), optional [whisper] line and a chevron that turns
/// down when [expanded]. Counts go in [whisper] with their unit ("39 livros"),
/// never as a bare number badge.
class FoldHeader extends StatelessWidget {
  final String title;
  final bool expanded;
  final VoidCallback onToggle;

  /// Stroke tone. Null: place stroke.
  final Color? accent;

  /// Supporting line under the title.
  final String? whisper;

  /// Screen reader label/hint. Label defaults to [title].
  final String? semanticsLabel;
  final String? semanticsHint;

  final EdgeInsetsGeometry padding;

  const FoldHeader({
    super.key,
    required this.title,
    required this.expanded,
    required this.onToggle,
    this.accent,
    this.whisper,
    this.semanticsLabel,
    this.semanticsHint,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    final a = Appearance.of(context);
    final still = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      expanded: expanded,
      label: semanticsLabel ?? title,
      hint: semanticsHint,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            ActHaptics.tap();
            onToggle();
          },
          borderRadius: BorderRadius.circular(AppRadii.sm),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: padding,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CardHeader(label: title, accent: accent),
                        if (whisper != null)
                          Padding(
                            padding: const EdgeInsets.only(left: 13),
                            child: Text(
                              whisper!,
                              style: AppTypography.body(
                                size: 12,
                                height: 1.2,
                                color: a.textSecondary,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpace.sm),
                  AnimatedRotation(
                    turns: expanded ? 0.25 : 0,
                    duration: still ? Duration.zero : AppMotion.quick,
                    curve: AppMotion.enter,
                    child: ListChevron(color: a.textSecondary),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
