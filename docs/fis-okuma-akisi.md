# Fiş okuma akışı

Bir fiş fotoğrafının, kontrol ekranında düzenlenebilir bir `Receipt`'e dönüşene kadar geçtiği adımlar.

```mermaid
flowchart TD
    A[Kamera<br/>VisionKit] --> C[selectedImage]
    B[Galeri<br/>PhotosPicker] --> C
    C -->|onChange| D[recognizeText<br/>yön düzelt + Vision]
    D -->|"[TextPiece]"| E[buildRows<br/>konuma göre satır kur]
    E -->|"[String]"| F1[parseStoreName]
    E --> F2[parseDate]
    E --> F3[parseTotal]
    E --> F4[parseItems]
    F1 --> G[Receipt taslağı]
    F2 --> G
    F3 --> G
    F4 --> G
    G --> H[ReceiptReviewView<br/>toplam kontrolü]
    H -->|Kaydet| I[receipts listesi]
```

---

## 1. Resmi almak

**Kamera** (`DocumentScannerView`)
- `VNDocumentCameraViewController`, `UIViewControllerRepresentable` ile SwiftUI'ya bağlı.
- Coordinator delegate'i dinler. Tarama bitince `scan.imageOfPage(at:)` ile sayfaları toplar, `onScan` ile gönderir.
- Tarayıcı kenarları bulur ve eğikliği düzeltir. Gelen resim düz ve kırpılmıştır.

**Galeri** (`PhotosPicker`)
- `PhotosPickerItem` bir resim değil, resme giden bir referanstır.
- `loadTransferable(type: Data.self)` → `UIImage(data:)`
- Gelen resim kırpılmamıştır ve çoğu zaman **yan kaydedilmiştir** (bkz. 2. adım).

İki kaynak da sonucu aynı değişkene yazar: `selectedImage`. `onChange(of: selectedImage)` okumayı başlatır. Böylece sonraki her adım resmin nereden geldiğini bilmeden tek bir kez yazılır.

---

## 2. Metni ve konumunu okumak (`ReceiptTextRecognizer.recognizeText`)

**Girdi:** `UIImage` → **Çıktı:** `[TextPiece]`

```
1. cgImage al
2. Yönü çevir: CGImagePropertyOrientation(image.imageOrientation)
3. RecognizeTextRequest ayarla:
     recognitionLevel = .accurate
     usesLanguageCorrection = true        (customWords bununla çalışır)
     recognitionLanguages = [tr-TR]
     customWords = [TOPLAM, KDV, KREDİ, ...]
4. perform(on: cgImage, orientation: yön)  → gözlemler
5. Her gözlem için:
     metin = en iyi tahmin
     x     = kutunun sol kenarı
     y     = kutunun dikey ortası (origin.y + height / 2)
     → TextPiece(metin, x, y)
```

**Neden yön önemli?** iPhone dik çekilmiş fotoğrafın piksellerini yan yatmış kaydeder ve dosyaya "90° çevir" diye bir not ekler. `UIImage` bu notu okur, `cgImage` okumaz. Not Vision'a ayrıca verilmezse koordinatlar 90° dönük gelir: fişte aşağı inildikçe y yerine x değişir.

**Koordinatlar:** 0 ile 1 arasında, kâğıdın oranı olarak. Başlangıç noktası **sol alt köşe**: y büyüdükçe metin kâğıtta yukarıdadır.

---

## 3. Satırları kurmak (`ReceiptParser.buildRows`)

**Girdi:** `[TextPiece]` (karışık sırada) → **Çıktı:** `[String]` (fişin satırları)

Vision aynı satırdaki ürün adını, KDV oranını ve fiyatı ayrı parçalar olarak, karışık sırayla verir. Bunları birleştiren şey konumları: aynı satırdakilerin y'si hemen hemen aynıdır.

```
sıralı = parçaları y'ye göre büyükten küçüğe sırala     (yukarıdan aşağıya)
satırlar = []

her parça için (sıralı):
    son satırın y'si varsa VE |son satırın y'si − parça.y| < 0.01:
        parçayı son satıra ekle
    değilse:
        bu parçayla yeni bir satır başlat

her satır için:
    parçaları x'e göre küçükten büyüğe sırala           (soldan sağa)
    metinleri boşlukla birleştir

→ ["KINDER PINGUI 30GR %01 *25,75", "TOPLAM *258,40", ...]
```

**Eşik (0.01):** Gerçek fişte satırlar arası mesafe yaklaşık 0.027, aynı satırdaki parçaların farkı 0.003'ün altında. 0.01 ikisini güvenle ayırıyor.

Fonksiyon Vision'dan bağımsızdır: elle yazılmış sahte `TextPiece`'lerle test edilir.

---

## 4. Ayrıştırmak (`ReceiptParser`)

Dört fonksiyonun hepsi aynı girdiyi alır: satırlar (`[String]`).

### `parseAmount(_ text: String) -> Decimal?`, yardımcı fonksiyon

```
regex: (\d[\d.]*,\d{2})(\s*TL)?$
       "rakamlar (binlik noktaları olabilir), virgül, iki rakam, varsa TL, satır sonu"

eşleşme yoksa → nil
yakalanan kısımdan (match.1) sadece rakamları ve virgülü tut
Decimal(string:, locale: tr_TR) ile çevir
```

- Sadece regex'in **yakaladığı kısım** temizlenir. Bütün satır temizlenirse `"POŞETİ 43 %20 *1,00"` → `43201` olur.
- Vergi numarası, tarih ve `%01` virgül + iki rakamla bitmediği için reddedilir.

### `parseStoreName(from:) -> String?`

```
ilk 10 satır için:
    satırı Türkçe kurala göre büyük harfe çevir (i → İ)
    bilinen marketler sözlüğündeki bir anahtar satırda geçiyorsa → görünen adı döndür
hiçbiri eşleşmediyse → ilk boş olmayan satır
satır yoksa → nil
```

### `parseDate(from:) -> Date?`

```
her satır için:
    regex: (\d{2})[/.](\d{2})[/.](\d{4})   → gün, ay, yıl
    DateComponents ile Date oluştur
    oluşan tarihten gün/ay/yıl'ı geri oku
    fişte yazanla aynıysa → Date döndür
bulunamazsa → nil
```

Geri okuma adımı gerekli, çünkü `Calendar` geçersiz tarihleri reddetmez, taşırır: `31/02` sessizce 3 Mart olur.

### `parseTotal(from:) -> Decimal?`

```
her satırı parseAmount'tan geçir, nil olanları at
en büyük tutarı döndür
```

### `parseItems(from:) -> [ReceiptItem]`

```
yasaklı kelimeler = [TOPLAM, KDV, KREDİ, KREDI, NAKİT, PARA ÜSTÜ, TUTAR]

her satır için:
    fiyatı varsa (parseAmount) VE yasaklı kelime içermiyorsa:
        ad    = satırı kelimelere böl, son ikisini at (KDV ve fiyat), birleştir
        fiyat = parseAmount(satır)
        → ReceiptItem(ad, fiyat)
```

---

## 5. Taslak ve kontrol

```swift
Receipt(
    storeName: parseStoreName(lines) ?? "",
    date:      parseDate(lines)      ?? .now,
    amount:    parseTotal(lines)     ?? 0,
    items:     parseItems(lines)
)
```

Ayrıştırıcı bulamadığında `nil` döner, varsayılana sonucu kullanan yer karar verir.

`ReceiptReviewView` fişin bir kopyasıyla çalışır. Kalemlerin toplamı fişte basılı toplamla karşılaştırılır, fark varsa uyarı gösterilir. Kullanıcı bir değeri düzelttiğinde toplam yeniden hesaplanır. Kaydet'e basılınca kopya `onSave` ile listeye eklenir.

---

## Bilinen sınırlar

| Sınır | Neden | Olası çözüm |
|---|---|---|
| Nakit fişlerde toplam yanlış | "En büyük tutar" NAKİT'i seçer | Satırlar artık düzgün geldiği için `TOPLAM` satırının tutarını almak |
| `TOPLAM` yanlış okunursa (`FOPLAM`) sahte kalem oluşur | Yasaklı kelime eşleşmez | Kontrol ekranındaki toplam uyarısı yakalar |
| KDV hiç okunmazsa ürün adının son kelimesi kaybolur | "Son iki kelimeyi at" kuralı | Fiyattan önceki kelime KDV şeklinde mi diye kontrol etmek |
| Mağaza adı yanlış okunursa (`POK MARKETLER`) sözlük eşleşmez | Vision hatası | Kullanıcının düzeltmesini hatırlamak (v1.1) |
| Kısa sözlük anahtarları (`FİLE`) ürün adında eşleşebilir | `contains` metnin içinde de arar | Kelime sınırı: `\bFİLE\b` |
| Eğik galeri fotoğraflarında satırlar karışabilir | Satırın iki ucu farklı yükseklikte | Kamerayla tarama, eşiği ayarlamak |
