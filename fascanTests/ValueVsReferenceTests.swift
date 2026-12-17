//
//  ValueVsReferenceTests.swift
//  fascan
//
//  Created by Ferhat on 17.12.2026.
//

import Testing
import Foundation


@testable import fascan

struct Card { var name:String}

struct ValueVsReferenceTests {
    @Test func structCopyIsIndependent() {
        let original = Card(name: "Migros")
        var copy = original
        copy.name = "BİM"
        
        #expect(original.name == "Migros")
    }
    
    
    @Test func classCopyIsNotIndependent() {
        let original = Receipt(storeName: "Migros", date: .now, amount: 0, items: [])
        let copy = original
        copy.storeName = "BİM"
        #expect(original.storeName == "BİM")
        
    }
}
