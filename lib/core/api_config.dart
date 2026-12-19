/// API ile ilgili sabit ayarlar tek bir yerde durur.
/// Adres değişirse sadece bu dosyayı düzenlemek yeter.
class ApiConfig {
  ApiConfig._(); // Bu sınıftan nesne üretilmesin, sadece sabitleri taşısın.

  static const String baseUrl = 'https://mobilab-task-api.vercel.app';

  /// API bilerek yavaş olabiliyor. 15 saniyeden uzun süren isteği
  /// "zaman aşımı" sayıp kullanıcıya hata gösteriyoruz.
  static const Duration timeout = Duration(seconds: 15);

  /// Hata alınca kullanıcıyı hemen üzmeden kaç kez sessizce tekrar deneyelim.
  static const int maxRetries = 2;

  /// Bir sayfada kaç etkinlik isteyelim (API 1-50 arası kabul ediyor).
  static const int pageSize = 10;
}
