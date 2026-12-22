//
//  ReceiptParser+Debug.swift
//  fascan
//
//  Created by Ferhat on 22.12.2026.
//

import Foundation

#if DEBUG
extension ReceiptParser {

    func printDebugReport(rows: [String]) {
        let store = parseStoreName(from: rows) ?? "—"
        let date = parseDate(from: rows)?.formatted(date: .numeric, time: .omitted) ?? "—"
        let total = parseTotal(from: rows)

        print("FİŞ OKUMA RAPORU")
        print("Mağaza : \(store)")
        print("Tarih  : \(date)")
        print("Toplam : \(total.map(money) ?? "—")")

        print("Satırlar (\(rows.count))")
        for (index, row) in rows.enumerated() {
            let number = String(format: "%02d", index + 1)
            let amount = parseAmount(row).map(money) ?? ""
            print(" \(number) │ \(padLeft(amount, 9)) │ \(row)\(tag(for: row))")
        }
    }

    private func tag(for row: String) -> String {
        let upper = row.uppercased()
        if upper.contains("TOPLAM") { return "   [toplam]" }
        if isUnitPriceLine(row) { return "   [birim fiyat]" }
        if upper.contains("INDIRI") || upper.contains("İNDİRİ") || upper.contains("PROMOSYON") {
            return "   [indirim?]"
        }
        return ""
    }

    private func money(_ value: Decimal) -> String {
        value.formatted(.number.precision(.fractionLength(2)).locale(Locale(identifier: "tr_TR")))
    }

    private func padLeft(_ text: String, _ width: Int) -> String {
        String(repeating: " ", count: max(0, width - text.count)) + text
    }

    private func padRight(_ text: String, _ width: Int) -> String {
        text + String(repeating: " ", count: max(0, width - text.count))
    }
}
#endif
