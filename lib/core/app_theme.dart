import 'package:material_ui/material_ui.dart';

/// Açık ve koyu tema tek bir "tohum" renkten üretilir.
/// Material 3 bu renkten uyumlu bir renk paleti çıkarır.
class AppTheme {
  AppTheme._();

  static const _seed = Color(0xFF3D5AFE);

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    );
    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      cardTheme: CardThemeData(
        clipBehavior: Clip.antiAlias,
        elevation: 0,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      chipTheme: const ChipThemeData(showCheckmark: false),
    );
  }
}
