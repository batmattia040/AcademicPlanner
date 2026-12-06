import 'package:flutter/material.dart';

class AppColors {
  // Colori "fissi" (non variano con il tema chiaro/scuro)
  static const Color purpleSfumatura = Color(0xFF7B61FF);
  static const Color orange = Colors.orange;
  static const Color bianco = Colors.white;

  // Colori per etichettare gli impegni
  static const List<Color> coloriImpegno = [
    Colors.purple,
    Colors.orange,
    Colors.red,
    Colors.blue,
    Colors.green,
    purpleSfumatura,
  ];

  // Colori TEMA SCURO
  // Colore dello sfondo
  static const Color sfondoScuro = Color(0xFF15161A);


  // Colori per i Widgets e i vari elementi
  static const Color scuroWidgetCard = Color(0xFF1E1F26); // Colore utile nella studioPageUI per il timer
  static const Color scuroWidgetCalendario = Color(0xFF1E1E1E); // Colore del widget del calendario
  static const Color scuroWidgetTrasparente = Color(0x14FFFFFF); // Utile per la UI degli impegni

  static const Color scuroTestoBianco = Color(0xFFFFFFFF);
  static const Color scuroTestoGrigioChiaro = Color(0xB3FFFFFF);
  static const Color scuroTestoGrigioMedio = Color(0xFF9E9E9E);
  static const Color scuroTestoTabDisattiva = Color(0xFFB0BEC5);
  static const Color scuroTestoTitoliSezioni = Color(0x61FFFFFF); // Per la pagina degli impegni e delle impostazioni 
  static const Color scuroTestoSuggerimenti = Color(0x3DFFFFFF); // Per la pagina degli impegni e delle impostazioni

  static const Color scuroStatoVerde = Colors.green;
  static const Color scuroStatoBlu = Colors.blueAccent;
  static const Color scuroStatoRosso = Colors.redAccent;
  static const Color scuroLineaDivisione = Colors.white10;


  // Colori TEMA CHIARO
  // Colore dello sfondo
  static const Color sfondoChiaro = Color(0xFFF5F5F7);

  // Colori per i widgets e per i vali elementi
  static const Color chiaroWidgetCard = Color(0xFFFFFFFF);
  static const Color chiaroWidgetCalendario = Color(0xFFE5E5EA);
  static const Color chiaroWidgetTrasparente = Color(0x0D000000);

  static const Color chiaroTestoScuro = Color(0xFF1C1C1E);
  static const Color chiaroTestoGrigioScuro = Color(0xFF3A3A3C);
  static const Color chiaroTestoGrigioMedio = Color(0xFF8E8E93);
  static const Color chiaroTestoTabDisattiva = Color(0xFFAEAEB2);
  static const Color chiaroTestoTitoliSezioni = Color(0xFFAEAEB2);
  static const Color chiaroTestoSuggerimenti = Color(0xFFC7C7CC);

  static const Color chiaroStatoVerde = Color(0xFF34C759);
  static const Color chiaroStatoBlu = Color(0xFF007AFF);
  static const Color chiaroStatoRosso = Color(0xFFFF3B30);
  static const Color chiaroLineaDivisione = Color(0x33000000);
}

class AppThemeColors extends ThemeExtension<AppThemeColors> {
  final Color background;
  final Color card;
  final Color text;
  final Color mutedText;
  final Color settingsSubtitle;
  final Color divider;
  final Color success;
  final Color info;
  final Color error;
  final Color inactiveTab;
  final Color skipIcon;
  final Color timerShadowTop;
  final Color timerShadowBottom;

  const AppThemeColors({
    required this.background,
    required this.card,
    required this.text,
    required this.mutedText,
    required this.settingsSubtitle,
    required this.divider,
    required this.success,
    required this.info,
    required this.error,
    required this.inactiveTab,
    required this.skipIcon,
    required this.timerShadowTop,
    required this.timerShadowBottom,
  });

  static final light = AppThemeColors(
    background: AppColors.sfondoChiaro,
    card: AppColors.chiaroWidgetCard,
    text: AppColors.chiaroTestoScuro,
    mutedText: AppColors.chiaroTestoGrigioMedio,
    settingsSubtitle: AppColors.chiaroTestoGrigioScuro,
    divider: AppColors.chiaroLineaDivisione,
    success: AppColors.chiaroStatoVerde,
    info: AppColors.chiaroStatoBlu,
    error: AppColors.chiaroStatoRosso,
    inactiveTab: AppColors.chiaroTestoTabDisattiva,
    skipIcon: AppColors.chiaroTestoScuro,
    timerShadowTop: Colors.grey.withValues(alpha: 0.3),
    timerShadowBottom: Colors.grey.withValues(alpha: 0.4),
  );

  static final dark = AppThemeColors(
    background: AppColors.sfondoScuro,
    card: AppColors.scuroWidgetCard,
    text: AppColors.scuroTestoBianco,
    mutedText: AppColors.scuroTestoGrigioMedio,
    settingsSubtitle: AppColors.scuroTestoGrigioMedio,
    divider: AppColors.scuroLineaDivisione,
    success: AppColors.scuroStatoVerde,
    info: AppColors.scuroStatoBlu,
    error: AppColors.scuroStatoRosso,
    inactiveTab: AppColors.scuroTestoTabDisattiva,
    skipIcon: AppColors.bianco,
    timerShadowTop: Colors.black.withValues(alpha: 0.5),
    timerShadowBottom: Colors.black.withValues(alpha: 0.7),
  );

  @override
  AppThemeColors copyWith({
    Color? background,
    Color? card,
    Color? text,
    Color? mutedText,
    Color? settingsSubtitle,
    Color? divider,
    Color? success,
    Color? info,
    Color? error,
    Color? inactiveTab,
    Color? skipIcon,
    Color? timerShadowTop,
    Color? timerShadowBottom,
  }) {
    return AppThemeColors(
      background: background ?? this.background,
      card: card ?? this.card,
      text: text ?? this.text,
      mutedText: mutedText ?? this.mutedText,
      settingsSubtitle: settingsSubtitle ?? this.settingsSubtitle,
      divider: divider ?? this.divider,
      success: success ?? this.success,
      info: info ?? this.info,
      error: error ?? this.error,
      inactiveTab: inactiveTab ?? this.inactiveTab,
      skipIcon: skipIcon ?? this.skipIcon,
      timerShadowTop: timerShadowTop ?? this.timerShadowTop,
      timerShadowBottom: timerShadowBottom ?? this.timerShadowBottom,
    );
  }

  @override
  AppThemeColors lerp(ThemeExtension<AppThemeColors>? other, double t) {
    if (other is! AppThemeColors) return this;
    return AppThemeColors(
      background: Color.lerp(background, other.background, t)!,
      card: Color.lerp(card, other.card, t)!,
      text: Color.lerp(text, other.text, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
      settingsSubtitle: Color.lerp(settingsSubtitle, other.settingsSubtitle, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      success: Color.lerp(success, other.success, t)!,
      info: Color.lerp(info, other.info, t)!,
      error: Color.lerp(error, other.error, t)!,
      inactiveTab: Color.lerp(inactiveTab, other.inactiveTab, t)!,
      skipIcon: Color.lerp(skipIcon, other.skipIcon, t)!,
      timerShadowTop: Color.lerp(timerShadowTop, other.timerShadowTop, t)!,
      timerShadowBottom: Color.lerp(timerShadowBottom, other.timerShadowBottom, t)!,
    );
  }
}
