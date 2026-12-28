//
//  ClassifyTest.swift
//  fascan
//
//  Created by Ferhat on 28.12.2026.
//

import Testing
import Foundation


@testable import fascan



struct ClassifyTest {
    let parser = ReceiptParser()

    
    @Test func notebookIsNotAReceipt(){
        let lines = ["Matematik ödevi", "sayfa 12-15", "Pazartesi teslim"]
        let result = parser.classify(lines)
        
        guard case .notAReceipt = result else {
            Issue.record("Defter satırları fiş olarak algılandı")
            return
        }
    }
    
    
    
    @Test func receiptLinesBecomeDraft(){
        let lines = ["X MARKET", "12/02/2026", "SALATALIK KG %1 *100,00", "TOPLAM *100,00"]
        let result = parser.classify(lines)
            guard case .receipt(let draft) = result else {
                Issue.record("Fiş satırları reddedildi")
                return
            }
            #expect(draft.amount == Decimal(100))
    }
}
