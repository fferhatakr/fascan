//
//  ReceiptParser+Items.swift
//  fascan
//
//  Created by Ferhat on 21.12.2026.
//


import Foundation
extension ReceiptParser{
    
    /// Satırlardan kalemleri (ad + fiyat) çıkarır.
    /// - Girdi: `buildRows`'tan gelen, yukarıdan aşağıya sıralı satırlar.
    /// - TOPLAM satırında durur; sonrası ödeme ve KDV bilgisidir.
    func parseItems(from rows: [String]) -> [ReceiptItemDraft] {
        var items: [ReceiptItemDraft] = []
        var pendingName: String? = nil
        let nonItemWords = ["TOPLAM", "KDV", "KREDİ", "KREDI", "NAKİT", "PARA ÜSTÜ", "TUTAR","ARA TOP"]
        for row in rows {
            let upperRow = row.uppercased()
            
            // Kalemler toplamdan önce biter. Sonrası (Pluxee, KREDİ, KDV tablosu) kalem değil. See #4
            if upperRow.contains("TOPLAM") || upperRow.contains("TOPKDV"){
                break
            }
            
            // Fiyatsız satır: bir sonraki satırın adı olabilir, beklet.
            // Birim fiyat satırları ("0,360 KG X ...") ad değildir bekletme. See #3
            if parseAmount(row) == nil {
                if !isUnitPriceLine(row){
                    pendingName = row
                    continue
                }
            }
            if parseAmount(row) != nil && !nonItemWords.contains(where: {word in row.contains(word)}) && !isUnitPriceLine(row) {
                
                // Son kelime fiyat, her zaman at. Ondan önceki sadece KDV'ye (%..) benziyorsa at.
                // Vision %10'u "510" okursa KDV tanınmaz, adda kalır; kaybolan bir kelimeden daha iyidir. See #2
                var words = row.split(separator: " ").dropLast()
                if let last = words.last, isVatToken(String(last)) {
                    words = words.dropLast()
                }
                var name = words.joined(separator: " ")
                
                // Satırda sadece fiyat varsa ("*125,00"), adı bekleyen satırdan al.
                if name.isEmpty , let pending = pendingName {
                    name = pending
                }
                
                // İndirim satırları (ör. Migros Money indirimi) negatif fiyatlı kalem olarak eklenir
                if !name.isEmpty {
                    var price = parseAmount(row)!
                    if isDiscountLine(row) {
                        price = -abs(price)
                    }
                    items.append(ReceiptItemDraft(name: name, price: price))
                }
                
                // Kullanılmayan bekleyen ad (ör. "33 gr") ilgisiz bir kaleme yapışmasın.
                pendingName = nil

            }
        }
        return items
    }
    
    
    func isUnitPriceLine(_ line: String)-> Bool{
        return line.uppercased().contains(" X ")
    }
    
    
    func isVatToken(_ word: String) -> Bool{
        return word.hasPrefix("%")
    }
    
    
    func isDiscountLine(_ line: String) -> Bool {
        let discountWords = ["İNDİRİ", "INDIRI", "PROMOSYON"]
        let upper = line.uppercased(with: Locale(identifier: "tr_TR"))
        return discountWords.contains(where: {upper.contains($0)})
    }
}
