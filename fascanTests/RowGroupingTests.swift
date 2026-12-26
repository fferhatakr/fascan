//
//  RowGroupingTests.swift
//  fascan
//
//  Created by Ferhat on 26.12.2026.
//

import Foundation
import Testing


@testable import fascan

struct RowGroupingTests {
    let parser = ReceiptParser()
    
    @Test func buildRowsGroupsByHeight() {
        let pieces = [
            TextPiece(text: "*25,75", x: 0.9, y: 0.50),
            TextPiece(text: "KİNDER PINGUI", x: 0.1, y: 0.501),
            TextPiece(text: "%01", x: 0.6, y: 0.499),
            TextPiece(text: "TOPLAM", x: 0.1, y: 0.30),
        ]
        let rows = parser.buildRows(from: pieces)
        #expect(rows == ["KİNDER PINGUI %01 *25,75", "TOPLAM"])
        
    }
    
    
}
