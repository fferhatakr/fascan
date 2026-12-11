//
//  ReceiptParser.swift
//  fascan
//
//  Created by Ferhat on 12.12.2026.
//

import SwiftUI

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
    
    
    
}
