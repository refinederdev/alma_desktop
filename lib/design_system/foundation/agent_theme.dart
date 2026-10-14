import 'package:flutter/material.dart';

import 'agent_palette.dart';
import 'agent_tokens.g.dart';
import 'agent_typography.dart';

abstract final class AgentTheme {
  static ThemeData build({
    required Brightness brightness,
    Locale locale = const Locale('en'),
  }) {
    final p = AgentPalette.forBrightness(brightness);
    final text = AgentTypography.build(locale, p.text);
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AgentRadius.control),
          borderSide: BorderSide(color: color, width: width),
        );

    final scheme = ColorScheme(
      brightness: brightness,
      primary: p.primary,
      onPrimary: p.onPrimary,
      secondary: p.info,
      onSecondary: p.surface,
      secondaryContainer: p.selection,
      onSecondaryContainer: p.selectionText,
      error: p.danger,
      onError: p.surface,
      surface: p.surface,
      onSurface: p.text,
      surfaceContainerHighest: p.surfaceMuted,
      outline: p.controlBorder,
      outlineVariant: p.border,
      primaryContainer: p.selection,
      onPrimaryContainer: p.selectionText,
      errorContainer: p.dangerBackground,
      onErrorContainer: p.danger,
    );

    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AgentRadius.control),
    );
    final sharedButton = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(0, AgentSize.control)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(
          horizontal: AgentSpace.lg,
          vertical: AgentSpace.sm,
        ),
      ),
      shape: WidgetStatePropertyAll(buttonShape),
      textStyle: WidgetStatePropertyAll(text.labelLarge),
      side: WidgetStateProperty.resolveWith(
        (states) => BorderSide(
          color: states.contains(WidgetState.focused)
              ? p.focus
              : Colors.transparent,
          width: 2,
        ),
      ),
      animationDuration: AgentMotion.feedback,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.canvas,
      extensions: [p],
      textTheme: text,
      fontFamily: locale.languageCode == 'ar'
          ? AgentFont.arabic
          : AgentFont.latin,
      dividerColor: p.border,
      dividerTheme: DividerThemeData(color: p.border, thickness: 1, space: 1),
      iconTheme: IconThemeData(color: p.textSecondary, size: 20),
      appBarTheme: AppBarTheme(
        backgroundColor: p.surface,
        foregroundColor: p.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: text.titleMedium,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: sharedButton.copyWith(
          elevation: const WidgetStatePropertyAll(0),
          side: WidgetStateProperty.resolveWith(
            (states) => BorderSide(
              color: states.contains(WidgetState.focused)
                  ? p.onPrimary
                  : Colors.transparent,
              width: 2,
            ),
          ),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return p.disabledBackground;
            }
            if (states.contains(WidgetState.hovered)) return p.primaryHovered;
            return p.primary;
          }),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? p.disabledText
                : p.onPrimary,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: sharedButton.copyWith(
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) =>
                states.contains(WidgetState.disabled) ? p.disabledText : p.text,
          ),
          side: WidgetStateProperty.resolveWith(
            (states) => BorderSide(
              color: states.contains(WidgetState.focused)
                  ? p.focus
                  : p.controlBorder,
              width: states.contains(WidgetState.focused) ? 2 : 1,
            ),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: sharedButton.copyWith(
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? p.disabledText
                : p.primary,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size.square(AgentSize.control),
          ),
          foregroundColor: WidgetStatePropertyAll(p.textSecondary),
          side: WidgetStateProperty.resolveWith(
            (states) => BorderSide(
              color: states.contains(WidgetState.focused)
                  ? p.focus
                  : Colors.transparent,
              width: 2,
            ),
          ),
          shape: WidgetStatePropertyAll(buttonShape),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surface,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AgentSpace.md,
          vertical: AgentSpace.md,
        ),
        border: border(p.controlBorder),
        enabledBorder: border(p.controlBorder),
        focusedBorder: border(p.focus, 2),
        errorBorder: border(p.danger),
        focusedErrorBorder: border(p.danger, 2),
        disabledBorder: border(p.border),
        hintStyle: text.bodyMedium!.copyWith(color: p.textSecondary),
        errorStyle: text.bodySmall!.copyWith(color: p.danger),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.primary,
        selectionColor: p.selection,
        selectionHandleColor: p.primary,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: p.text,
          borderRadius: BorderRadius.circular(AgentRadius.control),
        ),
        textStyle: text.bodySmall!.copyWith(color: p.surface),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AgentRadius.dialog),
        ),
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium,
      ),
      splashFactory: NoSplash.splashFactory,
    );
  }
}
