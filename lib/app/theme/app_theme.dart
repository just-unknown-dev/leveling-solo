import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_tokens.dart';
import 'app_typography.dart';

/// Builds the Material 3 themes of the "Calm System": Night and Day.
///
/// Component text styles all derive from the text theme, so every label
/// renders in DM Sans (a bare `TextStyle` would fall back to Roboto).
abstract final class AppTheme {
  static ThemeData night() => fromTokens(AppTokens.night);

  static ThemeData day() => fromTokens(AppTokens.day);

  /// The Day theme (kept for older call sites).
  static ThemeData light() => day();

  static ThemeData fromTokens(AppTokens t) {
    final dark = t.isNight;
    final tint = Color.alphaBlend(t.manaTint, t.surface);
    final scheme = ColorScheme(
      brightness: t.brightness,
      primary: t.mana,
      onPrimary: t.onMana,
      primaryContainer: tint,
      onPrimaryContainer: t.text,
      secondary: t.mana,
      onSecondary: t.onMana,
      secondaryContainer: tint,
      onSecondaryContainer: t.text,
      tertiary: t.reward,
      onTertiary: t.onMana,
      error: t.danger,
      onError: dark ? t.bg : Colors.white,
      surface: t.surface,
      onSurface: t.text,
      onSurfaceVariant: t.text2,
      surfaceContainerLowest: t.bg,
      surfaceContainerLow: t.surface,
      surfaceContainer: t.surface,
      surfaceContainerHigh: t.raised,
      surfaceContainerHighest: t.raised,
      outline: t.line,
      outlineVariant: t.line,
      shadow: t.shadow,
      scrim: Colors.black,
      inverseSurface: t.text,
      onInverseSurface: t.bg,
      inversePrimary: t.mana,
      surfaceTint: Colors.transparent,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: t.brightness,
      colorScheme: scheme,
      fontFamily: AppTypography.sans,
    );
    final text = AppTypography.textTheme(base.textTheme, t);
    final label = text.labelLarge!;
    final radius14 = BorderRadius.circular(14);
    const selected = WidgetState.selected;
    const disabled = WidgetState.disabled;

    OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: radius14,
          borderSide: BorderSide(color: color, width: width),
        );

    return base.copyWith(
      scaffoldBackgroundColor: t.bg,
      canvasColor: t.bg,
      cardColor: t.surface,
      dividerColor: t.line,
      hintColor: t.muted,
      disabledColor: t.muted,
      textTheme: text,
      primaryTextTheme: text.apply(bodyColor: t.onMana, displayColor: t.onMana),
      iconTheme: IconThemeData(color: t.text),
      extensions: [t, AppTextStyles.from(t)],
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: t.mana,
        selectionColor: t.mana.withValues(alpha: 0.3),
        selectionHandleColor: t.mana,
      ),
      appBarTheme: AppBarThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        foregroundColor: t.text,
        iconTheme: IconThemeData(color: t.text),
        actionsIconTheme: IconThemeData(color: t.text2),
        titleTextStyle: text.titleLarge!.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: t.text,
        ),
        toolbarTextStyle: text.bodyMedium,
        systemOverlayStyle: dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
      cardTheme: CardThemeData(
        color: t.surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: t.line),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: t.mana,
          foregroundColor: t.onMana,
          disabledBackgroundColor: t.raised,
          disabledForegroundColor: t.muted,
          minimumSize: const Size(64, 50),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          shape: const StadiumBorder(),
          textStyle: label.copyWith(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: t.text,
          backgroundColor: t.surface,
          disabledForegroundColor: t.muted,
          minimumSize: const Size(64, 50),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          side: BorderSide(color: t.line),
          shape: const StadiumBorder(),
          textStyle: label.copyWith(fontSize: 15),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: t.mana,
          disabledForegroundColor: t.muted,
          minimumSize: const Size(48, 44),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          shape: const StadiumBorder(),
          textStyle: label,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: t.raised,
          foregroundColor: t.text,
          elevation: 0,
          minimumSize: const Size(64, 50),
          shape: const StadiumBorder(),
          textStyle: label,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: t.text2),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: t.mana,
        foregroundColor: t.onMana,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: const StadiumBorder(),
        extendedTextStyle: label.copyWith(fontWeight: FontWeight.w700),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: t.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: inputBorder(t.line),
        enabledBorder: inputBorder(t.line),
        disabledBorder: inputBorder(t.line.withValues(alpha: 0.5)),
        focusedBorder: inputBorder(t.mana, 1.5),
        errorBorder: inputBorder(t.danger),
        focusedErrorBorder: inputBorder(t.danger, 1.5),
        labelStyle: text.bodyMedium!.copyWith(color: t.text2),
        floatingLabelStyle: text.bodyMedium!.copyWith(color: t.text2),
        hintStyle: text.bodyMedium!.copyWith(color: t.muted),
        helperStyle: text.bodySmall!.copyWith(color: t.muted),
        errorStyle: text.bodySmall!.copyWith(color: t.danger),
        prefixStyle: text.bodyLarge!.copyWith(color: t.text2),
        suffixStyle: text.bodyLarge!.copyWith(color: t.text2),
        counterStyle: text.bodySmall!.copyWith(color: t.muted),
        prefixIconColor: t.text2,
        suffixIconColor: t.text2,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: t.raised,
        selectedColor: tint,
        disabledColor: t.raised.withValues(alpha: 0.5),
        side: WidgetStateBorderSide.resolveWith(
          (states) => states.contains(selected)
              ? BorderSide(color: t.mana)
              : BorderSide(color: t.raised),
        ),
        labelStyle: label.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: WidgetStateColor.resolveWith(
            (states) => states.contains(selected)
                ? t.text
                : states.contains(disabled)
                ? t.muted
                : t.text2,
          ),
        ),
        secondaryLabelStyle: label.copyWith(fontSize: 13, color: t.text),
        checkmarkColor: t.mana,
        showCheckmark: true,
        iconTheme: IconThemeData(color: t.text2, size: 18),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        shape: const StadiumBorder(),
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        selectedShadowColor: Colors.transparent,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(selected) ? tint : t.surface,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(selected)
                ? t.text
                : states.contains(disabled)
                ? t.muted
                : t.text2,
          ),
          iconColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(selected) ? t.mana : t.text2,
          ),
          textStyle: WidgetStateProperty.resolveWith(
            (states) => label.copyWith(
              fontWeight: states.contains(selected)
                  ? FontWeight.w700
                  : FontWeight.w500,
            ),
          ),
          side: WidgetStateProperty.resolveWith(
            (states) =>
                BorderSide(color: states.contains(selected) ? t.mana : t.line),
          ),
          minimumSize: const WidgetStatePropertyAll(Size(48, 44)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: t.navBar,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: 0,
        height: 72,
        indicatorColor: t.mana.withValues(alpha: 0.14),
        indicatorShape: const StadiumBorder(),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => text.labelSmall!.copyWith(
            fontSize: 11,
            fontWeight: states.contains(selected)
                ? FontWeight.w600
                : FontWeight.w500,
            color: states.contains(selected) ? t.mana : t.muted,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 22,
            color: states.contains(selected) ? t.mana : t.muted,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: t.navBar,
        elevation: 0,
        indicatorColor: t.mana.withValues(alpha: 0.14),
        indicatorShape: const StadiumBorder(),
        labelType: NavigationRailLabelType.all,
        selectedIconTheme: IconThemeData(size: 22, color: t.mana),
        unselectedIconTheme: IconThemeData(size: 22, color: t.muted),
        selectedLabelTextStyle: text.labelSmall!.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: t.mana,
        ),
        unselectedLabelTextStyle: text.labelSmall!.copyWith(
          fontSize: 11,
          color: t.muted,
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: t.text,
        unselectedLabelColor: t.text2,
        indicatorColor: t.mana,
        dividerColor: t.line,
        labelStyle: label.copyWith(fontWeight: FontWeight.w700),
        unselectedLabelStyle: label.copyWith(fontWeight: FontWeight.w500),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(selected) ? t.onMana : t.muted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(selected) ? t.mana : t.raised,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(selected) ? t.mana : t.line,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(selected) ? t.mana : Colors.transparent,
        ),
        checkColor: WidgetStatePropertyAll(t.onMana),
        side: BorderSide(color: t.muted, width: 1.5),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(selected) ? t.mana : t.muted,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: t.mana,
        inactiveTrackColor: t.raised,
        thumbColor: t.mana,
        overlayColor: t.mana.withValues(alpha: 0.12),
        activeTickMarkColor: t.onMana.withValues(alpha: 0.4),
        inactiveTickMarkColor: t.line,
        valueIndicatorColor: t.raised,
        valueIndicatorTextStyle: text.labelMedium!.copyWith(color: t.text),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: t.mana,
        linearTrackColor: t.raised,
        circularTrackColor: Colors.transparent,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: t.raised,
        contentTextStyle: text.bodyMedium!.copyWith(color: t.text),
        actionTextColor: t.mana,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: radius14,
          side: BorderSide(color: t.line),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: t.surface,
        modalBackgroundColor: t.surface,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: t.line,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: t.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: t.line),
        ),
        titleTextStyle: text.titleLarge!.copyWith(color: t.text),
        contentTextStyle: text.bodyMedium!.copyWith(color: t.text2),
        iconColor: t.mana,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: t.raised,
        surfaceTintColor: Colors.transparent,
        textStyle: text.bodyMedium,
        labelTextStyle: WidgetStatePropertyAll(text.bodyMedium),
        shape: RoundedRectangleBorder(
          borderRadius: radius14,
          side: BorderSide(color: t.line),
        ),
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(t.raised),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        ),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(textStyle: text.bodyLarge),
      listTileTheme: ListTileThemeData(
        iconColor: t.text2,
        textColor: t.text,
        titleTextStyle: text.bodyLarge!.copyWith(color: t.text),
        subtitleTextStyle: text.bodySmall!.copyWith(color: t.text2),
        leadingAndTrailingTextStyle: text.labelMedium!.copyWith(color: t.text2),
      ),
      tooltipTheme: TooltipThemeData(
        textStyle: text.bodySmall!.copyWith(color: t.bg),
        decoration: BoxDecoration(
          color: t.text,
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: t.danger,
        textColor: dark ? t.bg : Colors.white,
        textStyle: text.labelSmall,
      ),
      dividerTheme: DividerThemeData(color: t.line, thickness: 1),
    );
  }
}
