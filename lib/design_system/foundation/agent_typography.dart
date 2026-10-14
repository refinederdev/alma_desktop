import 'package:flutter/material.dart';

import 'agent_tokens.g.dart';

abstract final class AgentTypography {
  static TextTheme build(Locale locale, Color color) {
    final arabic = locale.languageCode == 'ar';
    TextStyle style(double size, int weight, double lineHeight) => TextStyle(
      fontFamily: arabic ? AgentFont.arabic : AgentFont.latin,
      fontFamilyFallback: [arabic ? AgentFont.latin : AgentFont.arabic],
      fontSize: size,
      fontWeight: FontWeight.values[(weight ~/ 100) - 1],
      fontVariations: [FontVariation('wght', weight.toDouble())],
      height: arabic ? lineHeight + 0.2 : lineHeight,
      color: color,
      letterSpacing: 0,
    );

    return TextTheme(
      displaySmall: style(AgentTypeSize.display, 600, 1.2),
      headlineMedium: style(AgentTypeSize.pageTitle, 700, 1.25),
      titleLarge: style(AgentTypeSize.sectionTitle, 600, 1.35),
      titleMedium: style(AgentTypeSize.listTitle, 600, 1.4),
      titleSmall: style(AgentTypeSize.label, 600, 1.4),
      bodyLarge: style(AgentTypeSize.listTitle, 400, 1.5),
      bodyMedium: style(AgentTypeSize.body, 400, 1.5),
      bodySmall: style(AgentTypeSize.caption, 400, 1.5),
      labelLarge: style(AgentTypeSize.label, 600, 1.4),
      labelMedium: style(AgentTypeSize.label, 500, 1.4),
      labelSmall: style(AgentTypeSize.caption, 500, 1.4),
    );
  }

  /// Keep amounts and durations aligned without changing their reading order.
  static TextStyle numeric(TextStyle base) =>
      base.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
