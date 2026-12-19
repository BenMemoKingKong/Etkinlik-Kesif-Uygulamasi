import 'package:intl/intl.dart';

/// Tarihleri Türkçe ve okunaklı göstermek için yardımcı fonksiyonlar.
class Formatters {
  Formatters._();

  static final _day = DateFormat('d MMMM y, EEEE', 'tr_TR');
  static final _short = DateFormat('d MMM y • HH:mm', 'tr_TR');
  static final _time = DateFormat('HH:mm', 'tr_TR');

  /// Örnek: "21 Eki 2026 • 18:00"
  static String shortDateTime(DateTime date) => _short.format(date);

  /// Örnek: "21 Ekim 2026, Çarşamba"
  static String longDate(DateTime date) => _day.format(date);

  /// Örnek: "18:00 – 20:00"
  static String timeRange(DateTime start, DateTime end) =>
      '${_time.format(start)} – ${_time.format(end)}';
}
