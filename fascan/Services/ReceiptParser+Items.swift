//
//  ReceiptParser+Items.swift
//  fascan
//
//  Created by Ferhat on 21.12.2026.
//


import Foundation
extension ReceiptParser{
    func parseItems(from rows: [String]) -> [ReceiptItemDraft] {
        var items: [ReceiptItemDraft] = []
        let nonItemWords = ["TOPLAM", "KDV", "KREDİ", "KREDI", "NAKİT", "PARA ÜSTÜ", "TUTAR"]
        for row in rows {
            let upperRow = row.uppercased()
            if upperRow.contains("TOPLAM") || upperRow.contains("TOPKDV"){
                break
            }
            if parseAmount(row) != nil && !nonItemWords.contains(where: {word in row.contains(word)}) && !isUnitPriceLine(row) {
                var words = row.split(separator: " ").dropLast()
                if let last = words.last, isVatToken(String(last)) {
                    words = words.dropLast()
                }
                let name = words.joined(separator: " ")
                items.append(ReceiptItemDraft(name: name, price: parseAmount(row)!))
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
}
