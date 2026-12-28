//
//  AmountParsingTests.swift
//  fascan
//
//  Created by Ferhat on 26.12.2026.
//


import Testing
import Foundation


@testable import fascan



struct AmountParsingTests {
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
    
    @Test func totalFromSokReceipt(){
        let lines = ["TOPKDV", "FOPLAM", "*8,39", "*258,40", "KRFDİ", "*258,40"]
        #expect(parser.parseTotal(from: lines) == Decimal(string: "258.40"))
    }
    @Test func totalFromCashReceipt() {
        let lines = ["TOPLAM *258,40", "NAKİT *300,00", "PARA ÜSTÜ *41,60"]
      
        #expect(parser.parseTotal(from: lines) == Decimal(string: "258.40"))
        
    }
    
    @Test func parsesAmountsWithOcrNoise() {
        let parser = ReceiptParser()
        #expect(parser.parseAmount("SELPAK CEP MENDIL %20 *54. , 95") == Decimal(string: "54.95"))
        #expect(parser.parseAmount("FELIX YAVRU SIGIR ET %20 x39, ,95") == Decimal(string: "39.95"))
        #expect(parser.parseAmount("TOPLAM *460 27") == Decimal(string: "460.27"))
        #expect(parser.parseAmount("TEL : 8503102278") == nil)
    }
}
