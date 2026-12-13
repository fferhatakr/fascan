<div align="center">

![Platform](https://img.shields.io/badge/platform-iOS%2026-000000?style=for-the-badge&logo=apple&logoColor=white)
![Swift](https://img.shields.io/badge/swift-6-F05138?style=for-the-badge&logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/ui-SwiftUI-0A84FF?style=for-the-badge&logo=swift&logoColor=white)
![Vision](https://img.shields.io/badge/ocr-Vision-34C759?style=for-the-badge&logo=apple&logoColor=white)
![Privacy](https://img.shields.io/badge/veri-cihazda%20kal%C4%B1r-8E8E93?style=for-the-badge)

<h1>fascan</h1>

<h3>Cihaz Üzerinde Çalışan Market Fişi Takibi</h3>

<p><i>Market fişini tara, paranın nereye gittiğini gör.</i></p>

<table>
  <tr>
    <th>Tanıtım</th>
    <th>Fiş listesi</th>
    <th>Fişi kontrol et</th>
  </tr>
  <tr>
    <td><img src="docs/screenshots/onboarding.png" width="240" alt="Tanıtım ekranı"></td>
    <td><img src="docs/screenshots/list.png" width="240" alt="Fiş listesi"></td>
    <td><img src="docs/screenshots/review.png" width="240" alt="Fişi kontrol et ekranı"></td>
  </tr>
</table>

</div>

---

## Nedir?

fascan, market fişlerini iPhone'un kamerasıyla tarar, metni cihazın üzerinde okur ve harcamaları düzenli bir listeye dönüştürür. Hesap açmak gerekmez, sunucu yoktur; fişler telefondan hiçbir yere gönderilmez.

> **Durum:** Aktif geliştirme. Tarama, metin tanıma ve kontrol ekranı çalışıyor; metni yapılandırılmış veriye dönüştürme ve kalıcı kayıt sırada. Ayrıntılar için [Yol haritası](#yol-haritası).

---

## Özellikler

| Özellik | Durum |
|---|---|
| Kamerayla tarama; kenar algılama ve perspektif düzeltme | Tamamlandı |
| Galeriden fiş fotoğrafı seçme | Tamamlandı |
| Cihaz üzerinde metin tanıma (Türkçe karakter desteğiyle) | Tamamlandı |
| Kaydetmeden önce kontrol ekranı: tüm alanlar düzenlenebilir | Tamamlandı |
| Kalem toplamı ile fiş toplamı tutmazsa uyarı | Tamamlandı |
| Mağaza, tarih, toplam ve kalemleri otomatik ayırma | Geliştiriliyor |
| Kalıcı kayıt | Planlandı |
| Aylık ve mağaza bazlı harcama özeti | Planlandı |

## Nasıl çalışır

```mermaid
flowchart LR
    A[Kamera<br/>VisionKit] --> C[UIImage]
    B[Galeri<br/>PhotosPicker] --> C
    C --> D[Metin tanıma<br/>Vision]
    D --> E[Ayrıştırma<br/>geliştiriliyor]
    E --> F[Kontrol ekranı<br/>SwiftUI Form]
    F -->|Kaydet| G[Fiş listesi]
```

Kamera ve galeri aynı noktada birleşir: ikisi de tek bir `UIImage` üretir. Bu sayede metin tanıma, ayrıştırma ve kontrol adımları görüntünün kaynağından bağımsız çalışır ve tek bir kez yazılır.

## Teknik kararlar
Fişin okunmasından kaydedilmesine kadar bütün adımlar: [Fiş okuma akışı](docs/fis-okuma-akisi.md)

**Gizlilik: her şey cihazda.**
Fişler satın alma alışkanlıklarını, gidilen mağazaları ve saatleri gösterir. Bu yüzden metin tanıma bir bulut servisi yerine Vision ile cihazda yapılıyor. Uygulama ağ isteği atmıyor ve hesap gerektirmiyor.

**Para birimi için `Decimal`.**
`Double`, 0,1 gibi değerleri tam olarak tutamaz; toplamlarda kuruş farkları oluşur. Tüm tutarlar `Decimal` olarak saklanıyor. `let x: Decimal = 642.75` yazımı değeri önce `Double`'dan geçirdiği için sabit değerler `Decimal(string:)` ile oluşturuluyor. Ekranda gösterim `formatted(.currency(code: "TRY"))` ile yapılıyor.

**Kaydetmeden önce kullanıcı onayı.**
Metin tanıma rakamları yüksek doğrulukla okurken ürün adlarında hata yapabiliyor. Bu yüzden okunan veri doğrudan kaydedilmiyor; önce bir kontrol ekranında gösteriliyor. Ekran, kalemlerin toplamını fişte basılı toplamla karşılaştırıyor; fark varsa iki tutarı da gösteren bir uyarı çıkıyor. Kullanıcı bir fiyatı düzelttiğinde toplam yeniden hesaplanıyor ve uyarı kendiliğinden kalkıyor.

**Düzenleme bir kopya üzerinde yapılıyor.**
Kontrol ekranı fişin bir kopyasıyla çalışıyor ve sonucu `onSave(Receipt)` / `onCancel()` closure'larıyla geri bildiriyor. "Vazgeç" seçildiğinde orijinal veri hiç değişmemiş oluyor.

**Satırların konuma göre yeniden kurulması.**
Vision, fişteki metni okuma sırasına göre değil, bloklar halinde döndürüyor: ürün adları, KDV oranları ve fiyatlar ayrı gruplar olarak geliyor ve grupların sırası okumadan okumaya değişebiliyor. Bu nedenle ayrıştırıcı satır sırasına güvenmeyecek; her metin parçasının görüntüdeki konumunu (`boundingBox`) kullanarak aynı hizadaki parçaları tek satırda birleştirecek.

**Türkçe ve alana özel kelimeler.**
Tanıma dili `tr-TR` olarak sabitlendi ve `TOPLAM`, `KDV`, `KREDİ` gibi fişlere özgü kelimeler `customWords` ile tanıtıldı. `customWords` dil düzeltme açıkken çalıştığı için bu ayar açık tutuluyor.


## Çalıştırma

**Gereksinimler:** Xcode 26, iOS 26

1. Depoyu klonla ve `fascan.xcodeproj` dosyasını aç.
2. Bir simülatör veya cihaz seç, **⌘R** ile çalıştır.

Kamera simülatörde çalışmaz. Simülatörde denemek için bir fiş fotoğrafını simülatör penceresine sürükle; fotoğraf galeriye eklenir ve uygulama içinden "Galeriden Seç" ile kullanılabilir. Kamerayla tarama için fiziksel bir iPhone gerekir.

---

<p align="center">
  Geliştiren <a href="https://github.com/fferhatakr">Ferhat Akar</a>
</p>
