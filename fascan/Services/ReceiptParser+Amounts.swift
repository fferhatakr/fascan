//
//  ReceiptParser+Amounts.swift
//  fascan
//
//  Created by Ferhat on 21.12.2026.
//
import Foundation

extension ReceiptParser {
    func parseAmount(_ text: String) -> Decimal? {
        guard let match = text.firstMatch(of: /(\d[\d.]*,\d{2})(\s*TL)?$/) else { return parseNoisyAmount(text) }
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
    
    func parseNoisyAmount(_ line:String) -> Decimal? {
        guard let newLine = line.firstMatch(of:/[*xX](-?[\d\s.,]+)$/) else {return nil}
        let tail = String(newLine.1)
        let searchs = [" ", ",", "."]
        let digits = tail.filter{ $0.isNumber }
        if !searchs.contains(where:{tail.contains($0)}){
            return nil
        }
        if (digits.count < 3){
            return nil
        }
        guard let  amount = Decimal(string:"\(digits.dropLast(2)).\(digits.suffix(2))") else {return nil}
        
        return tail.contains("-") ? -amount : amount
    }
}
