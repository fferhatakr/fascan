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
    
    
    func recognizeText(in image: UIImage) async throws -> [TextPiece]{
        let request = createRequest()
        var data: [TextPiece] = []
        guard let cgImage = image.cgImage else {return []}
        let orientation = CGImagePropertyOrientation(image.imageOrientation)
        let observations = try await request.perform(on: cgImage,orientation: orientation)
        
        
        for observation in observations {
            guard let candidate = observation.topCandidates(1).first else {continue}
            let box = observation.boundingBox
            let x = box.origin.x
            let y = box.origin.y + box.height / 2
            data.append(TextPiece(text: candidate.string, x: x, y: y))
        }
       return data
    }
}


// Kalıp Bir kod'dur.
extension CGImagePropertyOrientation {
    init(_ orientation: UIImage.Orientation) {
        switch orientation {
        case .up: self = .up
        case .down: self = .down
        case .left: self = .left
        case .right: self = .right
        case .upMirrored: self = .upMirrored
        case .downMirrored: self = .downMirrored
        case .leftMirrored: self = .leftMirrored
        case .rightMirrored: self = .rightMirrored
        @unknown default: self = .up
        }
    }
}


