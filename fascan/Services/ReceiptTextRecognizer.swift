//
//  ReceiptTextRecognizer.swift
//  fascan
//
//  Created by Ferhat on 6.12.2026.
//
import Vision
import SwiftUI


/// Fiş resmindeki yazıları satır satır okur.
struct ReceiptTextRecognizer {
    func createRequest() -> RecognizeTextRequest {
        var request = RecognizeTextRequest()
        request.recognitionLevel = .accurate
        
        // customWords bu ayar açıkken çalışır. Kapatınca "Locale not supported: tr"
        // uyarısı gider ama TOPLAM → FOPLAM okunur. Uyarı zararsız bu sebeble açık bırak.
        request.usesLanguageCorrection = true
        request.recognitionLanguages = [Locale.Language(identifier: "tr-TR")] // Vision bazı satırları Kiril alfabesine kaydırıyordu, dili sabitle
        request.customWords = ["TOPLAM", "KDV", "KREDİ","TOPKDV","TARİH","SAAT","FİŞ NO","ALIŞVERİŞ","POŞET","NO","ALIŞVERİŞ POŞETİ"]
        return request
        
    }
    
    
    func recognizeText(in image: UIImage) async throws -> [String]{
        let request = createRequest()
        
        // cgImage resmin yönünü (orientation) taşımıyor. Yan dönmüş fotoğraflar kötü okunursa ilk bakılacak yer burası.
        guard let cgImage = image.cgImage else {return []}
        let observations = try await request.perform(on: cgImage)
        
        //En iyi tahmin metnini alır.
        let texts = observations.compactMap {
                    $0.topCandidates(1).first?.string
                }
       return texts
    }
}



