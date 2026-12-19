# Etkinlik Keşif Uygulaması

Skylab MOBİLAB görevi için geliştirilmiş bir Flutter uygulaması. [MOBILAB Task API](https://mobilab-task-api.vercel.app/docs)'den etkinlikleri çeker; kullanıcı etkinlikleri listeleyip arayabilir, kategoriye göre filtreleyebilir, detayına bakabilir ve favorilerine ekleyebilir.

## Özellikler

**Zorunlu**
- Etkinlik listesi ve detay ekranı (açıklama, detay ekranında `/events/{id}` ile ayrıca çekilir)
- Başlık/etiket araması (`q`) ve kategori filtresi (`category`), birlikte de çalışır
- Favoriler: cihazda saklanır, uygulama kapanınca kaybolmaz; internet olmasa da favoriler sekmesi açılır
- Yükleniyor, hata ("Tekrar dene" butonuyla) ve boş liste durumları

**Bonus**
- Sonsuz kaydırma + "Daha fazla yükle" butonu (API'nin `hasMore` alanıyla)
- Açık/koyu tema, seçim kalıcı
- Animasyonlar: liste görselinin detay ekranına uçması (Hero), durumlar arası yumuşak geçiş, favori kalbinin zıplaması
- GitHub Actions CI: format kontrolü, analiz, testler ve web derlemesi

## Nasıl çalıştırılır

Gereken: [Flutter](https://docs.flutter.dev/get-started/install) 3.50 veya üstü (`flutter --version` ile kontrol edin, eskiyse `flutter upgrade`).

```bash
git clone https://github.com/BenMemoKingKong/Etkinlik-Kesif-Uygulamasi.git
cd Etkinlik-Kesif-Uygulamasi
flutter pub get
flutter run -d chrome      # tarayıcıda
flutter run                # bağlı Android cihaz / emulatörde
```

Testler:

```bash
flutter test
```

## Klasör yapısı

```
lib/
├── main.dart              # Başlangıç: servisleri ve provider'ları kurar
├── app.dart               # MaterialApp, tema bağlantısı
├── core/                  # Her yerde kullanılan ayarlar: API adresi, tema, tarih biçimleri
├── models/                # API verisinin Dart karşılıkları (Event, EventPage)
├── services/              # Dış dünya ile konuşan sınıflar: API (http) ve cihaz hafızası
├── providers/             # Ekranların durumu (state): liste, filtreler, favoriler, tema
├── screens/               # Tam sayfa ekranlar: ana sayfa, liste, detay, favoriler
└── widgets/               # Tekrar kullanılan parçalar: kart, favori butonu, durum görünümleri
test/                      # models, services ve providers için birim testleri
```

**Neden böyle?** Her katmanın tek bir işi var ve bağımlılık tek yönde akıyor: `screens → providers → services → models`.

- Ekranlar HTTP'yi ya da JSON'u bilmez; sadece provider'daki durumu çizer. Böylece arayüz değişince veri kodu etkilenmez.
- API ile ilgili her şey (zaman aşımı, tekrar deneme, hata mesajları) `ApiService` içinde, tek yerde. API'nin bilinçli olarak yavaş ve hatalı olabilmesi burada ele alınıyor.
- `ApiService` dışarıdan bir `http.Client` alıyor; testlerde sahte client verip 500 hatası, 404 gibi durumları internete çıkmadan deniyoruz.
- Proje küçük olduğu için özellik bazlı (feature-first) klasörler yerine katman bazlı yapı seçtim; dosya sayısı az ve her şey kolay bulunuyor.

## Önemli kararlar

| Karar | Neden |
| --- | --- |
| State yönetimi için **Provider** | Flutter ekibinin önerdiği, en az kavram gerektiren çözüm. Bu boyutta bir uygulama için Bloc/Riverpod fazla karmaşık olurdu. |
| İstekte **15 sn zaman aşımı + 2 tekrar deneme** | API bazen yavaş/hatalı. 5xx ve zaman aşımında kullanıcıya göstermeden önce artan beklemeyle tekrar deniyoruz; 404 gibi 4xx hatalar tekrar denenmiyor çünkü tekrar denemek düzeltmez. |
| Aramada **400 ms debounce** | Her harfte istek atmak yerine kullanıcı yazmayı bırakınca tek istek gider; yavaş API'yi gereksiz yormaz. |
| **İstek sayacı** (`_requestId`) | Hızlı arama değişikliklerinde, geç gelen eski cevabın yeni sonuçların üzerine yazmasını engeller. |
| Favorilerde **etkinliğin tamamını** saklamak | Sadece id saklasaydık favoriler ekranı için tekrar API'ye gitmek gerekirdi; API çökünce favoriler de görünmezdi. |
| Detayda **önce listedeki veriyi göstermek** | Kullanıcı boş ekran yerine anında başlık, tarih ve görseli görür; sadece açıklama yüklenir. |

## AI'yı nasıl kullandım

> Not: Bu bölüm taslaktır, son halini kendi cümlelerimle yazacağım.

**Araç:** Claude (Claude Code). Hem öğretmen hem de eş programcı olarak kullandım.

**Kurallarım:**
- Önce plan: kod yazdırmadan önce API dokümantasyonunu okutup adım adım bir plan çıkarttım.
- Her satırı anlamadan kabul etmedim; her dosyanın neden öyle yazıldığını sordum ve kodda açıklayıcı Türkçe yorumlar bıraktırdım.
- Kararları ben verdim (örn. Provider seçimi, favorilerde tüm veriyi saklamak); AI'dan seçenekleri ve artı/eksilerini istedim.
- Yazılan kodu testlerle (hata, tekrar deneme, sayfalama, favorilerin kalıcılığı) doğrulattım.

**Örnek promptlar:**
- "Görev metni ve API linki bu. Hiçbir şey bilmiyormuşum gibi, bana öğreterek adım adım bir plan hazırla."
- "API bazen yavaş ya da hatalı dönüyor. Uygulama bununla nasıl başa çıkmalı, seçenekleri ve neden birini seçtiğini anlat."
- "Favorileri kalıcı saklamak için hangi yolları kullanabilirim, bu proje için hangisi mantıklı?"
