//
//  DocumentScannerView.swift
//  fascan
//
//  Created by Ferhat on 5.12.2026.
//
import SwiftUI
import VisionKit


struct DocumentScannerView: UIViewControllerRepresentable {
    var onScan: ([UIImage]) -> Void
    var onCancel: () -> Void
    let onError:() -> Void
    func makeUIViewController(context: Context) -> VNDocumentCameraViewController {
        let scanner = VNDocumentCameraViewController()
        scanner.delegate = context.coordinator
        return scanner
    }

    func updateUIViewController(_ uiViewController: VNDocumentCameraViewController, context: Context) { }

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    class Coordinator: NSObject, VNDocumentCameraViewControllerDelegate {
        let parent: DocumentScannerView
        init(parent: DocumentScannerView) { self.parent = parent }

        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan){
            //Kullanıcı fotoğrafı çekti ve bitti.
            var images: [UIImage] = []
            for i in 0..<scan.pageCount {
                let image = scan.imageOfPage(at: i)
                images.append(image)
            }
            parent.onScan(images)

        }

   
        func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController){
            parent.onCancel()
        }


        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFailWithError error: any Error){
            parent.onError()
            parent.onCancel()
        }
    }
}
