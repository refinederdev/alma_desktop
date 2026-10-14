import 'package:flutter/material.dart';

import 'agent_tokens.g.dart';

/// Semantic colors for the replacement presentation, independent of legacy UI.
@immutable
class AgentPalette extends ThemeExtension<AgentPalette> {
  const AgentPalette(this.colors);

  factory AgentPalette.forBrightness(Brightness brightness) => AgentPalette(
    brightness == Brightness.dark ? AgentTokens.dark : AgentTokens.light,
  );

  final Map<String, Color> colors;

  Color get canvas => colors['canvas']!;
  Color get surface => colors['surface']!;
  Color get surfaceMuted => colors['surfaceMuted']!;
  Color get text => colors['text']!;
  Color get textSecondary => colors['textSecondary']!;
  Color get border => colors['border']!;
  Color get controlBorder => colors['controlBorder']!;
  Color get primary => colors['primary']!;
  Color get primaryHovered => colors['primaryHovered']!;
  Color get onPrimary => colors['onPrimary']!;
  Color get focus => colors['focus']!;
  Color get selection => colors['selection']!;
  Color get selectionText => colors['selectionText']!;
  Color get positive => colors['positive']!;
  Color get positiveBackground => colors['positiveBackground']!;
  Color get warning => colors['warning']!;
  Color get warningBackground => colors['warningBackground']!;
  Color get danger => colors['danger']!;
  Color get dangerBackground => colors['dangerBackground']!;
  Color get info => colors['info']!;
  Color get infoBackground => colors['infoBackground']!;
  Color get disabledText => colors['disabledText']!;
  Color get disabledBackground => colors['disabledBackground']!;
  Color get shellStart => colors['shellStart']!;
  Color get shellEnd => colors['shellEnd']!;
  Color get shellText => colors['shellText']!;
  Color get shellMuted => colors['shellMuted']!;
  Color get brandIcon => colors['brandIcon']!;
  Color get heroStart => colors['heroStart']!;
  Color get heroEnd => colors['heroEnd']!;

  @override
  AgentPalette copyWith({Map<String, Color>? colors}) =>
      AgentPalette(Map.unmodifiable(colors ?? this.colors));

  @override
  AgentPalette lerp(covariant AgentPalette? other, double t) {
    if (other == null) return this;
    return AgentPalette(
      Map.unmodifiable({
        for (final key in colors.keys)
          key: Color.lerp(colors[key], other.colors[key], t)!,
      }),
    );
  }
}

extension AgentPaletteContext on BuildContext {
  AgentPalette get agentPalette => Theme.of(this).extension<AgentPalette>()!;
}
