//
//  ReceiptParser.swift
//  fascan
//
//  Created by Ferhat on 12.12.2026.
//

import Foundation

struct ReceiptParser {
    
    func parseAmount(_ text: String) -> Decimal? {
        guard text.firstMatch(of: /\d+,\d{2}$/) != nil else { return nil }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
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
        let knownStores = ["ŞOK": "ŞOK", "BİM": "BİM", "A101": "A101", "MİGROS": "Migros"]
        for line in lines.prefix(10){
            let upperLine = line.uppercased(with: Locale(identifier: "tr_TR"))
            for (key,name) in knownStores {
                if upperLine.contains(key){
                    return name
                }
            }
            
        }
        return lines.first(where: { !$0.isEmpty })
    }
    
}
