//
//  ReceiptParser+Header.swift
//  fascan
//
//  Created by Ferhat on 21.12.2026.
//
import Foundation

extension ReceiptParser {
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
    
    func normalize(_ text: String) -> String {
        text.uppercased(with: Locale(identifier: "tr_TR"))
            .folding(options:.diacriticInsensitive,locale: Locale(identifier: "tr_TR"))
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
            let normalizedLine = normalize(line)
            for (key,name) in knownStores {
                let normalizedKey = normalize(key)
                if normalizedLine.range(of: "\\b\(normalizedKey)\\b", options: .regularExpression) != nil {
                        return name
                    }
            }
            
        }
        return lines.first(where: { !$0.isEmpty })
    }
}
