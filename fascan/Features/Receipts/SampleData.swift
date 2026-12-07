//
//  SampleData.swift
//  fascan
//
//  Created by Ferhat on 7.12.2026.
//

import SwiftUI

extension Receipt {
    static let samples: [Receipt] = [
        // Toplam bilerek tutmuyor: kalemler 618,25, fiş 642,75 → uyarı testi için
        Receipt(storeName: "Migros", date: daysAgo(1), amount: tl("642.75"), items: [
            ReceiptItem(name: "SUT 1L TAM YAG", price: tl("42.50")),
            ReceiptItem(name: "EKMEK 350G", price: tl("15.00")),
            ReceiptItem(name: "DOMATES KG", price: tl("38.90")),
            ReceiptItem(name: "TAVUK BUT KG", price: tl("189.95")),
            ReceiptItem(name: "ZEYTINYAGI 1L", price: tl("249.90")),
            ReceiptItem(name: "YUMURTA 10LU", price: tl("82.00"))
        ]),
        Receipt(storeName: "ŞOK", date: daysAgo(3), amount: tl("116.50"), items: [
            ReceiptItem(name: "ALIŞVERİŞ POŞETİ", price: tl("1.00")),
            ReceiptItem(name: "FUSE TEA MANGO", price: tl("70.00")),
            ReceiptItem(name: "KİNDER PINGUI 30GR", price: tl("25.75")),
            ReceiptItem(name: "INDOMIE SEBZE", price: tl("19.75"))
        ]),
        Receipt(storeName: "BİM", date: daysAgo(8), amount: tl("218.40"), items: [
            ReceiptItem(name: "YUMURTA 10LU", price: tl("82.00")),
            ReceiptItem(name: "EKMEK 350G", price: tl("15.00")),
            ReceiptItem(name: "BEYAZ PEYNIR 500G", price: tl("121.40"))
        ]),
        Receipt(storeName: "A101", date: daysAgo(10), amount: tl("95.90"), items: [
            ReceiptItem(name: "MAKARNA 500G", price: tl("24.50")),
            ReceiptItem(name: "DOMATES SALCASI", price: tl("47.90")),
            ReceiptItem(name: "AYCICEK YAGI 1L", price: tl("23.50"))
        ])
    ]

    private static func tl(_ value: String) -> Decimal {
        Decimal(string: value)!
    }

    private static func daysAgo(_ days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: -days, to: .now)!
    }
}
