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
    
    @Test func totalFromSokReceipt(){
        let lines = ["TOPKDV", "FOPLAM", "*8,39", "*258,40", "KRFDİ", "*258,40"]
        #expect(parser.parseTotal(from: lines) == Decimal(string: "258.40"))
    }
    @Test func totalFromCashReceipt() {
        let lines = ["TOPLAM", "*258,40", "NAKİT", "*300,00", "PARA ÜSTÜ", "*41,60"]
        withKnownIssue("Satırlar konumla birleştirilince düzelecek") {
            #expect(parser.parseTotal(from: lines) == Decimal(string: "258.40"))
        }
    }
    
    @Test func dateWithDots() throws {
        let date = try #require(parser.parseDate(from: ["TARIH: 03.12.2026"]))
        let expected = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 3))!
        #expect(Calendar.current.isDate(date, inSameDayAs: expected))
        #expect(parser.parseDate(from: ["45/13/2026"]) == nil)
        #expect(parser.parseDate(from: ["31/02/2026"]) == nil)

    }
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
    
    
    @Test func xx() {
        let pieces = [
            TextPiece(text: "*25,75", x: 0.9, y: 0.50),
            TextPiece(text: "KİNDER PINGUI", x: 0.1, y: 0.501),
            TextPiece(text: "%01", x: 0.6, y: 0.499),
            TextPiece(text: "TOPLAM", x: 0.1, y: 0.30),
        ]
        let rows = parser.buildRows(from: pieces)
        #expect(rows == ["KİNDER PINGUI %01 *25,75", "TOPLAM"])
        
    }
    
    @Test func itemsFromSokReceipt(){
        let rows = [
                "POK MARKETLER TİC.A.Ş",
                "2427 SANSUN AZİZ İŞIK",
                "KORFEZ NH. AZİZ TŞIK BIV. NO: 36",
                "ATAKUN SAMSUN",
                "8140131899",
                "ANADOLU KURUMLAR V.D",
                "1Акін : 03/12/2026",
                "SAAT : 17:40:23",
                "NO :0178",
                "FIŞVERİŞ POŞETİ 43 %20 *1,00",
                "TUSE TEA MANGO VE AN 510 *70,00",
                "KINDER SÜTDİLMİ 2BGR 5.01 *18,25",
                "ER LAVIVA 35GR %01 *19,95",
                "BIS OLATA ICE&FIRE D %01 *34,50",
                "EII BROMHT INTENSE G %01 *24,95",
                "KINDER PINGUI 30GR %01 *25,75",
                "8T1 &RAX BAHARATLI 8 901 *24,50",
                "IRDOMLE SEBZE ÇEŞNIL %01 *19,75",
                "INDOMIE SPESIYAL ÇEŞ %01 *19,75",
                "TOPKDV *8,39",
                "TOPLAM *258,40",
                "KREDI *258,40"
            ]
        let items = parser.parseItems(from: rows)
        #expect(items.count == 10)
        #expect(items.first?.name == "FIŞVERİŞ POŞETİ 43")
        #expect(items.first?.price == Decimal(string: "1.00"))
        #expect(items.last?.name == "INDOMIE SPESIYAL ÇEŞ")
        #expect(items.last?.price == Decimal(string: "19.75"))
        
    }
}
