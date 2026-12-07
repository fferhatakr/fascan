//
//  Recaipt.swift
//  fascan
//
//  Created by Ferhat on 2.11.2026.
//
import SwiftUI

struct Receipt: Identifiable, Hashable {
    let id = UUID()
    var storeName: String
    var date: Date
    var amount: Decimal
    var items: [ReceiptItem]
}


struct ReceiptItem: Identifiable, Hashable {
    let id = UUID()
    var name: String
    var price: Decimal
}
