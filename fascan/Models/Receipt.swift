//
//  Receipt.swift
//  fascan
//
//  Created by Ferhat on 2.11.2026.
//
import Foundation
import SwiftData

@Model
final class Receipt {
    var storeName: String
    var date: Date
    var amount: Decimal
    @Relationship(deleteRule:.cascade) var items: [ReceiptItem]
    init(storeName:String,date:Date,amount:Decimal,items:[ReceiptItem]){
        self.storeName = storeName
        self.date = date
        self.amount = amount
        self.items = items
    }
}

@Model
final class  ReceiptItem{
    var name: String
    var price: Decimal
    init(
        name: String,
        price: Decimal) {
        self.name = name
        self.price = price
    }
}
