//
//  StoreNameTests.swift
//  fascan
//
//  Created by Ferhat on 26.12.2026.
//

import Foundation
import Testing


@testable import fascan

struct StoreNameTests{
    let parser = ReceiptParser()
    @Test func storeFromSokReceipt() {
        let lines = [
                "ŞOK MARKETLER TİC.A.Ş",
                "2427 SAMSUN AZİZ IŞIK",
                "KORFEZ MH.AZİZ IŞIK BLV.NO: 36",
                "ATAKUM SAMSUN",
                "8140131899"
            ]
        #expect(parser.parseStoreName(from: lines) == "ŞOK")
    }
    
    @Test func storeMapsToDisplayName() {
        #expect(parser.parseStoreName(from: ["Migros TİCARET A.Ş."]) == "Migros")
    }
    
    @Test func storeOnSecondLine() {
        #expect(parser.parseStoreName(from: ["*** MALİ FİŞ ***", "MİGROS TİCARET A.Ş."]) == "Migros")
    }
    @Test func storeLowercase() {
        #expect(parser.parseStoreName(from: ["migros ticaret"]) == "Migros")

    }
    @Test func unknownStoreFallsBack() {
        #expect(parser.parseStoreName(from: ["KÖŞE BAKKAL", "TARİH: 03.12.2026"]) == "KÖŞE BAKKAL")

    }
    @Test func noLinesReturnsNil() {
        #expect(parser.parseStoreName(from: []) == nil)
    }
    
    @Test func storeDoesNotMatchInsideWords() {
        let store = parser.parseStoreName(from: ["1234 SOKAK NO:5","LEZZET DURAGI"])

        #expect(store != "ŞOK")
        
    }
    
    @Test func storeMatchesWithoutDiacritics(){
        let storeOne = parser.parseStoreName(from: ["MIGROS"])
        let storeTwo = parser.parseStoreName(from: ["SOK MARKETLER"])
        #expect(storeOne == "Migros")
        #expect(storeTwo == "ŞOK")
    }
}
