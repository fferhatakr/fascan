//
//  DateParsingTests.swift
//  fascan
//
//  Created by Ferhat on 26.12.2026.
//


import Testing
import Foundation

@testable import fascan


struct DateParsingTests {
    let parser = ReceiptParser()
 
    @Test func dateWithDots() throws {
        let date = try #require(parser.parseDate(from: ["TARIH: 03.12.2026"]))
        let expected = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 3))!
        #expect(Calendar.current.isDate(date, inSameDayAs: expected))
        #expect(parser.parseDate(from: ["45/13/2026"]) == nil)
        #expect(parser.parseDate(from: ["31/02/2026"]) == nil)

    }
}
