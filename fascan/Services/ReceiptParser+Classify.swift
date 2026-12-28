//
//  ReceiptParser+Classify.swift
//  fascan
//
//  Created by Ferhat on 28.12.2026.
//

import Foundation



extension ReceiptParser {
    func classify(_ lines: [String]) -> ScanResult {
        let parser = ReceiptParser()
        let storeName = parser.parseStoreName(from: lines)
        let date = parser.parseDate(from: lines)
        let total = parser.parseTotal(from: lines)
        let items = parser.parseItems(from: lines)
        
        if total == nil && date == nil {
            return .notAReceipt
        }else{
            return .receipt(ReceiptDraft(storeName: storeName ?? "Bulunamadı", date: date ?? .now, amount: total ?? 0, items: items))
        }
    }
}
