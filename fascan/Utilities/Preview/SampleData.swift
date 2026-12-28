//
//  SampleData.swift
//  fascan
//
//  Created by Ferhat on 7.12.2026.
//

import SwiftUI

extension Receipt {
    static var samples: [Receipt] { [
        // ARALIK, toplam 1.073,55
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
        ]),

        // KASIM, toplam 1.240,00
        Receipt(storeName: "Migros", date: daysAgo(25), amount: tl("684.30"), items: [
            ReceiptItem(name: "TAVUK BUT KG", price: tl("189.95")),
            ReceiptItem(name: "DETERJAN 4KG", price: tl("494.35"))
        ]),
        Receipt(storeName: "BİM", date: daysAgo(38), amount: tl("372.80"), items: [
            ReceiptItem(name: "BEYAZ PEYNIR 500G", price: tl("121.40")),
            ReceiptItem(name: "KAHVE 200G", price: tl("251.40"))
        ]),
        Receipt(storeName: "ŞOK", date: daysAgo(47), amount: tl("182.90"), items: [
            ReceiptItem(name: "MEYVE SUYU 1L", price: tl("54.90")),
            ReceiptItem(name: "BISKUVI", price: tl("128.00"))
        ]),

        // EKİM, toplam 980,00
        Receipt(storeName: "Migros", date: daysAgo(55), amount: tl("512.60"), items: [
            ReceiptItem(name: "ZEYTINYAGI 1L", price: tl("249.90")),
            ReceiptItem(name: "PIRINC 2KG", price: tl("262.70"))
        ]),
        Receipt(storeName: "A101", date: daysAgo(68), amount: tl("95.90"), items: [
            ReceiptItem(name: "MAKARNA 500G", price: tl("24.50")),
            ReceiptItem(name: "DOMATES SALCASI", price: tl("47.90")),
            ReceiptItem(name: "AYCICEK YAGI 1L", price: tl("23.50"))
        ]),
        Receipt(storeName: "BİM", date: daysAgo(76), amount: tl("371.50"), items: [
            ReceiptItem(name: "YUMURTA 30LU", price: tl("236.50")),
            ReceiptItem(name: "TEREYAG 500G", price: tl("135.00"))
        ]),

        // EYLÜL, toplam 1.150,00
        Receipt(storeName: "Migros", date: daysAgo(88), amount: tl("803.20"), items: [
            ReceiptItem(name: "KIYMA KG", price: tl("649.90")),
            ReceiptItem(name: "SALATA MALZEMESI", price: tl("153.30"))
        ]),
        Receipt(storeName: "ŞOK", date: daysAgo(102), amount: tl("346.80"), items: [
            ReceiptItem(name: "BEYAZ PEYNIR 500G", price: tl("121.40")),
            ReceiptItem(name: "DETERJAN 1.5KG", price: tl("225.40"))
        ]),

        // AĞUSTOS, toplam 870,00
        Receipt(storeName: "A101", date: daysAgo(118), amount: tl("412.40"), items: [
            ReceiptItem(name: "KAHVE 200G", price: tl("251.40")),
            ReceiptItem(name: "CAY 1KG", price: tl("161.00"))
        ]),
        Receipt(storeName: "Migros", date: daysAgo(135), amount: tl("457.60"), items: [
            ReceiptItem(name: "TAVUK BUT KG", price: tl("189.95")),
            ReceiptItem(name: "KASAR 400G", price: tl("267.65"))
        ]),

        // TEMMUZ, toplam 1.010,00
        Receipt(storeName: "BİM", date: daysAgo(150), amount: tl("1010.00"), items: [
            ReceiptItem(name: "AYCICEK YAGI 5L", price: tl("589.90")),
            ReceiptItem(name: "UN 5KG", price: tl("420.10"))
        ])
    ] }

    private static func tl(_ value: String) -> Decimal {
        Decimal(string: value)!
    }

    private static func daysAgo(_ days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: -days, to: .now)!
    }
}
