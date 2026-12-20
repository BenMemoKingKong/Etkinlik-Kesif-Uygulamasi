# Etkinlik Keşif Uygulaması

Mobilab Task API'sinden etkinlikleri çeken bir Flutter uygulaması.

## Özellikler

- Etkinlik listesi ve detay ekranı
- Arama ve kategoriye göre filtreleme (sunucu tarafında)
- Favorilere ekleme, uygulama kapanınca da kalıcı
- Yükleniyor, hata (tekrar dene butonuyla) ve boş liste durumları
- Bozuk resim adreslerinde yedek görsel
- Sayfalama: listenin sonunda "Daha fazla yükle" butonu
- Açık/koyu tema düğmesi
- Listeden detaya geçerken resmin büyüyerek taşındığı Hero animasyonu
- GitHub Actions ile her push'ta `flutter analyze` ve `flutter test`

## Nasıl çalıştırılır

Gereksinim: Flutter 3.50 veya üstü.

```bash
git clone https://github.com/BenMemoKingKong/Etkinlik-Kesif-Uygulamasi.git
cd Etkinlik-Kesif-Uygulamasi
flutter pub get
flutter run -d chrome
```

## Klasör yapısı

```
lib/
├── main.dart                # Uygulamanın başlangıcı, tema, favorileri yükleme
├── event.dart               # Etkinlik modeli ve JSON dönüşümü
├── api_service.dart         # API istekleri, zaman aşımı ve hata kontrolü
├── favorites.dart           # Kalıcı favoriler ve kalp butonu
├── event_list_screen.dart   # Liste, arama, kategori ve durum ekranları
└── event_detail_screen.dart # Etkinlik detayı
```

Her dosya tek bir işten sorumlu. Proje küçük olduğu için alt klasörlere bölmedim, böylece her şey tek bakışta görünüyor. Veriyi getiren kod (api_service) ile ekranları ayırdım, böylece API değişirse ekranlara dokunmam gerekmiyor.

## Teknik kararlar

- **Zaman aşımı (10 sn):** API bazen yavaş. Cevap gelmezse kullanıcı sonsuza kadar beklemesin, hata ekranı ve "Tekrar dene" butonu görsün.
- **Sunucu tarafında arama:** Sadece indirilen etkinliklerde değil, tüm etkinliklerde aramak için API'nin `q` ve `category` parametrelerini kullandım.
- **Debounce (400 ms):** Her harfte istek atmamak için kullanıcı yazmayı bırakınca tek istek atılıyor.
- **Favorilerde sadece id saklama:** Etkinlik bilgisi zaten API'den geliyor, `shared_preferences` ile sadece id listesi tutuluyor.
- **Sayfalama için "Daha fazla yükle" butonu:** Sonsuz kaydırmadan daha basit ve hatada kontrol kullanıcıda kalıyor. 10'dan az etkinlik gelirse son sayfaya gelindiğini anlıyorum.
- **Tema için ValueNotifier:** Favorilerde kullandığım yöntemin aynısı, yeni bir paket eklemeye gerek kalmadı.
- **Hero animasyonu:** Kullanıcı hangi karta dokunduğunu, resmin detay ekranına taşınmasından gözüyle takip ediyor.
- **CI:** Bozuk kodun fark edilmeden main'e girmemesi için her push'ta analiz ve test çalışıyor.

## AI'ı nasıl kullandım

Bu projeye başlamadan önce Flutter ve Dart ile hiç çalışmamıştım, sadece biraz C biliyordum. Bu yüzden AI'dan (Claude) çok yardım aldım, ama onu kod yazdırmaktan çok öğretmen gibi kullandım.

İlk denemede AI uygulamanın tamamını tek seferde yazdı. Kod çalışıyordu ama hiçbir satırını açıklayamazdım, o yüzden kullanmadım. Projeyi sıfırdan açıp temel ekranları AI'ın anlatımıyla adım adım yazdım. Bonusları (sayfalama, koyu tema, animasyon, CI) ve son düzeltmeleri AI ekledi.

Koyduğum kurallar:

- Önce kavramı anlat, sonra kodu ver.
- Her satırın ne yaptığını açıkla, anlamadığımda tekrar ve daha basit anlat.
- Mümkünse C'deki karşılığıyla anlat (class ↔ struct gibi).
- Kodu ben yazayım, sen kontrol et.

Örnek promptlarım:

- "kurabiye ile metaforlaştırmadan adım adım bu adımdaki her şey ne yapıyor anlat"
- "super key işini kısa bir anlat sonra build fonksiyonuna geçelim"
- "bu import yazdığımız şey niye flutterın kendi kütüphanesi değil"
- "kalpleyebiliyorum ama işe yaradığını nereden anlayacağım"

AI'ın her söylediği doğru çıkmadı:

- Verdiği import satırı (`package:flutter/material.dart`) eski sürüme göreydi. Kendi projemin oluşturduğu dosyaya bakıp yeni sürümdeki `package:material_ui/material_ui.dart` ile değiştirdim.
- İlk versiyonda arama sadece ekrandaki 10 etkinlikte çalışıyordu. Fark edince API'nin kendi arama parametrelerini kullanacak şekilde değiştirdim.
