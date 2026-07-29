# GörevTakip — Akademik Çalışma Sistemi

GörevTakip, KPSS Ön Lisans 2026 için hazırlanmış; sunucu kullanmadan yalnızca
cihazdaki Hive veritabanıyla çalışan açık kaynak bir Flutter ders takip
uygulamasıdır. Android, iOS ve Windows hedeflerini destekler.

## Öne çıkanlar

- KPSS için 80 günlük, 95 oturumluk çalışma planı
- Öncelik sıralı dersler ve tarihe göre günlük çalışma akışı
- DGS Sayısal/Sözel konu yol haritası ve otomatik ilerleme
- Konuya özel YouTube çalışma aramaları ve çevrim içi test bağlantıları
- Görev ekleme, düzenleme, silme, tamamlama ve arama
- Açık/koyu tema ve tamamen yerel Hive veritabanı
- Android/iOS için cihaz içi hatırlatmalar; Windows'ta bildirim yok

## Akademik program

- Tarih aralığı: 16 Temmuz-3 Ekim 2026
- Toplam süre: 80 gün
- Toplam çalışma: 95 ders oturumu
- Aşamalar: Temel (1-30), Yoğun (31-55), Deneme (56-70), Final (71-80)
- Bütün başlangıç görevleri `isCompleted: false`

PDF'de bazı günlerde birden fazla ders bulunduğu için bu çalışmalar ayrı
oturumlara bölünmüştür. Böylece her görev yalnızca bir derse bağlıdır ve ders
bazında doğru filtrelenebilir.

## Ders önceliği

1. KPSS Türkçe - yaklaşık 30 soru, en kritik
2. KPSS Matematik - yaklaşık 30 soru, en kritik
3. KPSS Tarih - yaklaşık 27 soru, çok önemli
4. KPSS Coğrafya - yaklaşık 18 soru
5. KPSS Vatandaşlık - yaklaşık 9 soru
6. KPSS Güncel - yaklaşık 6 soru
7. KPSS Deneme - tam ve branş denemeleri

Varsayılan görev sırası çalışma tarihidir. Akademik öncelik sırası alternatif
sıralama olarak korunur.

## Görev formatı

Her seed görevi şu bilgileri içerir:

```text
Başlık: [Ders] - [Konu Adı]

• Ne çalışılacak: ...
• Nereden çalışılacak: YouTube + ÖSYM eski sorular
• Nasıl çalışılacak: Video izle → 30-40 soru çöz → yanlışları not al
• Hedef: ... soru
```

## Temel dosyalar

### `lib/data/initial_data.dart`

Yedi öncelikli dersi, PDF konu dağılımını ve 80 günlük programın 95 oturumunu
üretir. Ders ve konu öncelikleri burada tek merkezden tanımlanır.

### `lib/data/local_database.dart`

Hive kutularını açar ve sürümlü seed migration işlemini yürütür. Eski seed
görevleri yenilenirken kullanıcının kendi oluşturduğu görevler korunur.

### `lib/models/task_category.dart`

Ders adı, renk, akademik açıklama ve `sortOrder` alanlarını taşır.

### `lib/models/task_item.dart`

Görev verisinin yanında konu sırası, program günü ve
Temel/Yoğun/Deneme/Final aşamasını taşır.

### `lib/controllers/task_controller.dart`

Akademik sıralama, ders filtresi, arama, tamamlama, CRUD ve bildirim
senkronizasyonunu yönetir.

### `lib/screens/home_page.dart`

İnce AppBar, ilerleme çubuğu, öncelik sıralı ders kartları ve seçilen dersin
konu çalışmalarını gösteren akademik ana ekrandır.

### `lib/widgets/task_card.dart`

Program günü, çalışma aşaması ve tarihi gösteren kompakt çalışma kartıdır.

## Diğer özellikler

- Ders/kategori ekleme, düzenleme ve silme
- Görev ekleme, düzenleme, silme ve tamamlama
- Yerel zamanlanmış bildirimler
- Bildirimden ilgili göreve geçiş
- Açık ve karanlık tema
- Arama ve alternatif tarih sıralaması
- Tamamen çevrimdışı çalışma

## Kurulum

Flutter 3.38 veya daha yeni bir sürümle:

```bash
flutter pub get
flutter run
```

Windows sürümü için:

```bash
flutter build windows --release
```

Uygulama verileri her cihazda ayrı tutulur; telefon ile masaüstü arasında
senkronizasyon yapılmaz. Kaynak çalışma planının PDF dosyası depoya dahil
değildir.

## Doğrulama

```bash
flutter analyze
flutter test
```

Testler 80 günün eksiksiz olduğunu, yedi dersin doğru sırada üretildiğini,
zorunlu açıklama formatını ve bütün seed görevlerinin tamamlanmamış başladığını
doğrular.

## Lisans

Bu proje [MIT Lisansı](LICENSE) ile yayımlanır.
