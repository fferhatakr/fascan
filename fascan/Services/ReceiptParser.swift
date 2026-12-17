//
//  ReceiptParser.swift
//  fascan
//
//  Created by Ferhat on 12.12.2026.
//

import Foundation

struct ReceiptParser {
    
    func parseAmount(_ text: String) -> Decimal? {
        guard let match = text.firstMatch(of: /(\d[\d.]*,\d{2})(\s*TL)?$/) else { return nil }
        let trimmed = String(match.1).trimmingCharacters(in: .whitespacesAndNewlines)
        let digits = CharacterSet(charactersIn: "0123456789,")
        
        let cleanedDigits = trimmed
            .unicodeScalars.filter { digits.contains($0) }
            .map { String($0) }
            .joined()
        guard  !cleanedDigits.isEmpty else { return nil }
        return Decimal(string:cleanedDigits,locale:Locale(identifier: "tr_TR"))
    }
    
    func parseTotal(from lines: [String]) -> Decimal? {
        var amounts: [Decimal] = []
        if let lastRow = lines.last(where:{row in row.contains("TOPLAM") && !row.contains("KDV")}),
           let amount = parseAmount(lastRow) {
            return amount
        }
        for line in lines {
            guard let amount = parseAmount(line) else{continue}
            amounts.append(amount)
        }
        return amounts.max()
    }
    
    func parseDate(from lines: [String]) -> Date? {
        for line in lines {
            if let match = line.firstMatch(of: /(\d{2})[\/.](\d{2})[\/.](\d{4})/) ,
               let day = Int(match.1),let month = Int(match.2),let year = Int(match.3),
               let date =  Calendar.current.date(from: DateComponents(year: year, month: month, day: day) ){
                let check = Calendar.current.dateComponents([.day,.month,.year],from: date)
                if check.day == day && check.month == month && check.year == year {
                    return date
                }
                
            }
        }
        return nil
    }
    
    func parseStoreName(from lines: [String]) -> String? {
        let knownStores = [
            "MİGROS": "Migros",
            "MACROCENTER": "Macrocenter",
            "CARREFOUR": "CarrefourSA",
            "A101": "A101",
            "ŞOK": "ŞOK",
            "BİM": "BİM",
            "FİLE": "File",
            "HAKMAR": "Hakmar",
            "METRO": "Metro",
            "TARIM KREDİ": "Tarım Kredi",
            "MOPAŞ": "Mopaş",
            "ONUR MARKET": "Onur Market",
            "GRATİS": "Gratis",
            "ROSSMANN": "Rossmann",
            "WATSONS": "Watsons",
            "KÖFTECİ YUSUF": "Köfteci Yusuf",
        ]
        for line in lines.prefix(5){
            let upperLine = line.uppercased(with: Locale(identifier: "tr_TR"))
            for (key,name) in knownStores {
                if upperLine.contains(key){
                    return name
                }
            }
            
        }
        return lines.first(where: { !$0.isEmpty })
    }

    
    func buildRows(from pieces: [TextPiece]) -> [String]{
        var rows: [[TextPiece]] = []
        let sorted = pieces.sorted{ a,b in a.y > b.y}
                
        for piece in sorted {
            if let rowY = rows.last?.first?.y, rowY - piece.y < 0.01{
                rows[rows.count - 1].append(piece)
            }else{
                rows.append([piece])
            }
        }
        
        
        return rows.map { row  in
            row.sorted{ a , b in a.x < b.x}
                .map{ piece in piece.text }
                .joined(separator: " ")
        }
    }
    
    
    func parseItems(from rows: [String]) -> [ReceiptItemDraft] {
        var items: [ReceiptItemDraft] = []
        let nonItemWords = ["TOPLAM", "KDV", "KREDİ", "KREDI", "NAKİT", "PARA ÜSTÜ", "TUTAR"]
        for row in rows {
            if parseAmount(row) != nil && !nonItemWords.contains(where: {word in row.contains(word)}) {
                let name = row.split(separator: " ").dropLast(2).joined(separator: " ")
                items.append(ReceiptItemDraft(name: name, price: parseAmount(row)!))
            }
        }
        return items
    }
    
}
