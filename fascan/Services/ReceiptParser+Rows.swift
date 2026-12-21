//
//  ReceiptParser+Items.swift
//  fascan
//
//  Created by Ferhat on 21.12.2026.
//

import Foundation

extension ReceiptParser {
    func buildRows(from pieces: [TextPiece]) -> [String]{
        var rows: [[TextPiece]] = []
        let sorted = pieces.sorted{ a,b in a.y > b.y}
                
        for piece in sorted {
            if let rowY = rows.last?.first?.y, rowY - piece.y < 0.01{
                rows[rows.count - 1].append(piece)
            }else{
                rows.append([piece])
            }
        }
        return rows.map { row  in
            row.sorted{ a , b in a.x < b.x}
                .map{ piece in piece.text }
                .joined(separator: " ")
        }
    }
}
