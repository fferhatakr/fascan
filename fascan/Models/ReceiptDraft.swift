//
//  ReceiptDraft.swift
//  fascan
//
//  Created by Ferhat on 17.12.2026.
//

import Foundation

struct ReceiptItemDraft:Identifiable{
    let id = UUID()
    var name: String
    var price: Decimal
 
}


struct ReceiptDraft:Identifiable{
    let id = UUID()
    var storeName:String
    var date:Date
    var amount:Decimal
    var items:[ReceiptItemDraft]
}


extension ReceiptDraft{
    func makeReceipt() -> Receipt {
        var receiptItems: [ReceiptItem] = []

        for item in items{
            receiptItems.append(ReceiptItem(name: item.name, price: item.price))
        }
        
        return Receipt(storeName: storeName, date: date, amount: amount, items: receiptItems)
    }
}
