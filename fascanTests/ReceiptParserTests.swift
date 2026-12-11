//
//  ReceiptParserTests.swift
//  fascan
//
//  Created by Ferhat on 12.12.2026.
//

import Testing
import Foundation


@testable import fascan

struct ReceiptParserTests {
    let parser = ReceiptParser()

    @Test func amountWithStar() {
        #expect(parser.parseAmount("*258,40") == Decimal(string: "258.40"))
        #expect(parser.parseAmount("+25,75") == Decimal(string: "25.75"))
        #expect(parser.parseAmount("1.258,45") == Decimal(string: "1258.45"))
    }
    
    @Test func rejectsNonAmounts() {
        #expect(parser.parseAmount("8140131899") == nil)
        #expect(parser.parseAmount("03/12/2026") == nil)
        #expect(parser.parseAmount("%01 ") == nil)
    }
}
