//
//  ReceiptDraftTests.swift
//  fascan
//
//  Created by Ferhat on 17.12.2026.
//



import Testing
import Foundation


@testable import fascan

struct ReceiptDraftTests {
    
    
    @Test func makeReceiptCopiesAllFields() {
        let draft = ReceiptDraft(storeName: "Sok", date: .now, amount: 100.0, items: [
            ReceiptItemDraft(name: "Kalem1", price: 1.0),
            ReceiptItemDraft(name: "Kalem2", price: 2.0)]
        )
        let receipt = draft.makeReceipt()
        #expect(receipt.items.count == 2)
        #expect(receipt.items[0].name == "Kalem1")
        #expect(receipt.items[0].price == 1.0)
        #expect(receipt.storeName == "Sok")
        #expect(receipt.amount == 100.0)
    }
    
    @Test func noMismatchWarningWhenNothingWasRead(){
        let draft = ReceiptDraft(storeName: "", date: .now, amount: 0, items: [])
        #expect(!draft.hasTotalMismatch)
    }
}
