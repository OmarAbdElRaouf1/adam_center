import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The store's "Royal" palette: warm ivory, deep ink and champagne gold in
/// light mode; night black and gold in dark mode. Read it with
/// `context.palette`.
@immutable
class StoreColors extends ThemeExtension<StoreColors> {
  const StoreColors({
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.ink,
    required this.muted,
    required this.subtle,
    required this.gold,
    required this.goldLight,
    required this.goldSoft,
    required this.onGold,
    required this.onAccent,
    required this.cta,
    required this.onCta,
    required this.danger,
    required this.success,
    required this.warning,
    required this.shadow,
    required this.goldGradient,
    required this.nightGradient,
  });

  /// Page background.
  final Color background;

  /// Cards, sheets, bars.
  final Color surface;

  /// Inset areas: fields, placeholders, chips.
  final Color surfaceAlt;

  /// Hairlines and card borders.
  final Color border;

  /// Primary text and icons.
  final Color ink;

  /// Secondary text.
  final Color muted;

  /// Tertiary text, disabled icons.
  final Color subtle;

  /// Brand accent: prices, active states, links and icons.
  final Color gold;

  /// Light gold for marks on dark surfaces.
  final Color goldLight;

  /// Soft brand-tinted background for chips, badges and icon wells.
  final Color goldSoft;

  /// Content on [goldGradient].
  final Color onGold;

  /// Content on [accentGradient].
  final Color onAccent;

  /// Strong solid fill (ink in light, gold in dark).
  final Color cta;
  final Color onCta;

  final Color danger;
  final Color success;
  final Color warning;
  final Color shadow;

  /// Primary fill of buttons and selected states.
  final LinearGradient goldGradient;

  /// Deep ink panel (drawer header, login hero, banners).
  final LinearGradient nightGradient;

  /// Gold for small accents in both modes: rings, ribbons, underlines.
  LinearGradient get accentGradient => const LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: [Color(0xFFE9D19B), Color(0xFFC79E57), Color(0xFF9C7535)],
    stops: [0, 0.55, 1],
  );

  static const _goldGradient = LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: [Color(0xFFE9D19B), Color(0xFFC79E57), Color(0xFF9C7535)],
    stops: [0, 0.55, 1],
  );

  static const _night = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF26201A), Color(0xFF0D0B09)],
  );

  static const light = StoreColors(
    background: Color(0xFFF8F5EF),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFF1EBE0),
    border: Color(0xFFE8E0D2),
    ink: Color(0xFF15120E),
    muted: Color(0xFF6F675C),
    subtle: Color(0xFFA9A094),
    gold: Color(0xFFB48A47),
    goldLight: Color(0xFFE0C58C),
    goldSoft: Color(0xFFF5ECDA),
    onGold: Color(0xFF1B150C),
    onAccent: Color(0xFF1B150C),
    cta: Color(0xFF15120E),
    onCta: Color(0xFFF8F5EF),
    danger: Color(0xFFC2412D),
    success: Color(0xFF2F7D5B),
    warning: Color(0xFFC98A1B),
    shadow: Color(0x173B2A12),
    goldGradient: _goldGradient,
    nightGradient: _night,
  );

  static const dark = StoreColors(
    background: Color(0xFF0D0B09),
    surface: Color(0xFF1A1713),
    surfaceAlt: Color(0xFF25211B),
    border: Color(0xFF332D24),
    ink: Color(0xFFF3EEE6),
    muted: Color(0xFF9A9185),
    subtle: Color(0xFF6F675C),
    gold: Color(0xFFD4B06A),
    goldLight: Color(0xFFE9D19B),
    goldSoft: Color(0xFF2E271B),
    onGold: Color(0xFF1B150C),
    onAccent: Color(0xFF1B150C),
    cta: Color(0xFFD4B06A),
    onCta: Color(0xFF0D0B09),
    danger: Color(0xFFE0654F),
    success: Color(0xFF4FAE84),
    warning: Color(0xFFE0A63A),
    shadow: Color(0x66000000),
    goldGradient: _goldGradient,
    nightGradient: _night,
  );

  @override
  StoreColors copyWith() => this;

  @override
  StoreColors lerp(ThemeExtension<StoreColors>? other, double t) {
    if (other is! StoreColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return StoreColors(
      background: l(background, other.background),
      surface: l(surface, other.surface),
      surfaceAlt: l(surfaceAlt, other.surfaceAlt),
      border: l(border, other.border),
      ink: l(ink, other.ink),
      muted: l(muted, other.muted),
      subtle: l(subtle, other.subtle),
      gold: l(gold, other.gold),
      goldLight: l(goldLight, other.goldLight),
      goldSoft: l(goldSoft, other.goldSoft),
      onGold: l(onGold, other.onGold),
      onAccent: l(onAccent, other.onAccent),
      cta: l(cta, other.cta),
      onCta: l(onCta, other.onCta),
      danger: l(danger, other.danger),
      success: l(success, other.success),
      warning: l(warning, other.warning),
      shadow: l(shadow, other.shadow),
      goldGradient: LinearGradient.lerp(goldGradient, other.goldGradient, t)!,
      nightGradient: LinearGradient.lerp(
        nightGradient,
        other.nightGradient,
        t,
      )!,
    );
  }
}

extension StorePalette on BuildContext {
  StoreColors get palette =>
      Theme.of(this).extension<StoreColors>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? StoreColors.dark
          : StoreColors.light);
}

/// Full Material theme in the store's look, so stock widgets (fields,
/// dialogs, sheets, switches…) match the custom ones without per-widget
/// styling.
abstract class StoreTheme {
  static const fontFamily = 'Cairo';

  static ThemeData get light => _build(Brightness.light, StoreColors.light);

  static ThemeData get dark => _build(Brightness.dark, StoreColors.dark);

  static ThemeData _build(Brightness brightness, StoreColors p) {
    final isDark = brightness == Brightness.dark;

    TextStyle s(double size, FontWeight w, {double h = 1.45}) => TextStyle(
      fontFamily: fontFamily,
      fontSize: size.sp,
      fontWeight: w,
      height: h,
      color: p.ink,
    );
    final text = TextTheme(
      displayLarge: s(38, FontWeight.w800, h: 1.15),
      displayMedium: s(32, FontWeight.w800, h: 1.15),
      displaySmall: s(27, FontWeight.w800, h: 1.2),
      headlineLarge: s(25, FontWeight.w800, h: 1.25),
      headlineMedium: s(22, FontWeight.w700, h: 1.3),
      headlineSmall: s(20, FontWeight.w700, h: 1.3),
      titleLarge: s(19, FontWeight.w700, h: 1.35),
      titleMedium: s(16.5, FontWeight.w700, h: 1.4),
      titleSmall: s(15, FontWeight.w600, h: 1.4),
      bodyLarge: s(16, FontWeight.w400, h: 1.6),
      bodyMedium: s(14.5, FontWeight.w400, h: 1.6),
      bodySmall: s(13, FontWeight.w400, h: 1.5).copyWith(color: p.muted),
      labelLarge: s(15, FontWeight.w700, h: 1.2),
      labelMedium: s(13, FontWeight.w600, h: 1.2),
      labelSmall: s(11.5, FontWeight.w600, h: 1.2),
    );

    final scheme = ColorScheme(
      brightness: brightness,
      primary: p.gold,
      onPrimary: p.onGold,
      primaryContainer: p.goldSoft,
      onPrimaryContainer: p.ink,
      secondary: p.cta,
      onSecondary: p.onCta,
      error: p.danger,
      onError: Colors.white,
      surface: p.surface,
      onSurface: p.ink,
      onSurfaceVariant: p.muted,
      surfaceContainerLowest: p.background,
      surfaceContainerLow: p.surface,
      surfaceContainer: p.surface,
      surfaceContainerHigh: p.surfaceAlt,
      surfaceContainerHighest: p.surfaceAlt,
      outline: p.border,
      outlineVariant: p.border,
      shadow: p.shadow,
      inverseSurface: p.ink,
      onInverseSurface: p.background,
    );

    final radius = BorderRadius.circular(16.r);
    final fieldBorder = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: p.border),
    );
    final buttonShape = RoundedRectangleBorder(borderRadius: radius);
    final buttonPadding = EdgeInsets.symmetric(
      horizontal: 22.w,
      vertical: 15.h,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: fontFamily,
      colorScheme: scheme,
      primaryColor: p.gold,
      scaffoldBackgroundColor: p.background,
      canvasColor: p.background,
      splashFactory: InkSparkle.splashFactory,
      textTheme: text,
      primaryTextTheme: text,
      extensions: [p],
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: p.background,
        surfaceTintColor: Colors.transparent,
        foregroundColor: p.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: text.titleLarge,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        ),
      ),
      iconTheme: IconThemeData(color: p.ink, size: 22.sp),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.gold,
        selectionColor: p.gold.withValues(alpha: 0.25),
        selectionHandleColor: p.gold,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surface,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
        hintStyle: text.bodyMedium!.copyWith(color: p.subtle),
        labelStyle: text.bodyMedium!.copyWith(color: p.muted),
        floatingLabelStyle: text.bodyMedium!.copyWith(color: p.gold),
        prefixIconColor: WidgetStateColor.resolveWith(
          (s) => s.contains(WidgetState.focused) ? p.gold : p.muted,
        ),
        suffixIconColor: p.muted,
        errorStyle: text.bodySmall!.copyWith(color: p.danger, fontSize: 12.sp),
        border: fieldBorder,
        enabledBorder: fieldBorder,
        focusedBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: p.gold, width: 1.6),
        ),
        errorBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: p.danger),
        ),
        focusedErrorBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: p.danger, width: 1.6),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.cta,
          foregroundColor: p.onCta,
          elevation: 0,
          shape: buttonShape,
          padding: buttonPadding,
          textStyle: text.labelLarge,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.cta,
          foregroundColor: p.onCta,
          shape: buttonShape,
          padding: buttonPadding,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.ink,
          side: BorderSide(color: p.border, width: 1.2),
          shape: buttonShape,
          padding: buttonPadding,
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.gold,
          textStyle: text.labelLarge,
          shape: buttonShape,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: p.cta,
        foregroundColor: p.onCta,
        elevation: 0,
        shape: const CircleBorder(),
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22.r),
          side: BorderSide(color: p.border.withValues(alpha: 0.7)),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: p.ink,
        textColor: p.ink,
        titleTextStyle: text.titleSmall,
        subtitleTextStyle: text.bodySmall,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.surface,
        selectedColor: p.cta,
        labelStyle: text.labelMedium,
        secondaryLabelStyle: text.labelMedium!.copyWith(color: p.onCta),
        side: BorderSide(color: p.border),
        shape: const StadiumBorder(),
        showCheckmark: false,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26.r),
        ),
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: p.surface,
        elevation: 0,
        showDragHandle: true,
        dragHandleColor: p.border,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        ),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: p.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: p.surface,
        surfaceTintColor: Colors.transparent,
        textStyle: text.bodyMedium,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
          side: BorderSide(color: p.border),
        ),
      ),
      dividerTheme: DividerThemeData(color: p.border, thickness: 1, space: 1),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: p.gold,
        linearTrackColor: p.goldSoft,
        circularTrackColor: Colors.transparent,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.onGold : p.subtle,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.gold : p.surfaceAlt,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.gold : p.border,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.gold : Colors.transparent,
        ),
        checkColor: WidgetStatePropertyAll(p.onGold),
        side: BorderSide(color: p.subtle, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.gold : p.subtle,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? p.surfaceAlt : p.ink,
        contentTextStyle: text.bodyMedium!.copyWith(color: p.background),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
    );
  }
}
