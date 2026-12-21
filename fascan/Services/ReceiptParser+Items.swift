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
            if parseAmount(row) != nil && !nonItemWords.contains(where: {word in row.contains(word)}) && !isUnitPriceLine(row) {
                let name = row.split(separator: " ").dropLast(2).joined(separator: " ")
                items.append(ReceiptItemDraft(name: name, price: parseAmount(row)!))
            }
        }
        return items
    }
    
    
    func isUnitPriceLine(_ line: String)-> Bool{
        var upperLine = line.uppercased()
        return upperLine.contains(" X ")
    }
}
