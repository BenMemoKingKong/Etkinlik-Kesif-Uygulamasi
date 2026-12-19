/// API çağrısı başarısız olduğunda fırlatılan hata.
///
/// Kullanıcıya teknik ayrıntı ("SocketException...") yerine anlaşılır,
/// Türkçe bir mesaj göstermek için hatayı kendi sınıfımıza sarıyoruz.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => 'ApiException($statusCode): $message';
}
