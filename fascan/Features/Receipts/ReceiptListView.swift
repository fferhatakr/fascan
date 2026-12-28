//
//  ReceiptListView.swift
//  fascan
//
//  Created by Ferhat on 2.11.2026.
//

import SwiftUI
import PhotosUI
import Vision
import SwiftData
import AVFoundation

struct ReceiptListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Receipt.date,order: .reverse) private var receipts: [Receipt]
    @Environment(\.openURL) private var openURL
    
    @State private var isShowingDialog: Bool = false
    @State private var showCamera: Bool = false
    @State private var showGallery = false
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImage:UIImage?
    @State private var draft: ReceiptDraft?
    @State private var showCameraDenied = false
    @State private var showNotAReceipt = false
    @State private var showScanError = false
    
    private func startCamera(){
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            showCamera = true
        case .notDetermined:
            Task {
                let granted = await AVCaptureDevice.requestAccess(for: .video)
                if granted {showCamera = true} else {showCameraDenied = true}
            }
        case .denied , .restricted:
            showCameraDenied = true
        @unknown default:
            showCameraDenied = true
        }
    }
    var thisMonthReceipts:  [Receipt] {
        receipts.filter{receipt in
            Calendar.current.isDate(receipt.date, equalTo: .now, toGranularity: .month)
        }
    }
    var monthTotal:Decimal {
        var total:Decimal = 0
        for receipt in thisMonthReceipts{
            total += receipt.amount
            
        }
        return total
    }
    var sortedReceipts: [Receipt]{
        receipts.sorted { a, b in
            a.date>b.date
        }
    }
    
    var lastWeekReceipts : [Receipt]{
        guard let  oneWeekAgo = Calendar.current.date(byAdding: .weekOfYear, value: -1, to: .now) else {return []}
        return sortedReceipts.filter { receipt in
            Calendar.current.isDate(receipt.date,equalTo: oneWeekAgo,toGranularity: .weekOfYear)
        }
    }
    var thisWeekReceipts: [Receipt]{
        sortedReceipts.filter{receipt in
            return Calendar.current.isDate(receipt.date,equalTo: .now,toGranularity: .weekOfYear)
            
        }
    }
    
    var olderReceipts: [Receipt] {
        sortedReceipts.filter { receipt in
            !thisWeekReceipts.contains(receipt) && !lastWeekReceipts.contains(receipt)
        }
    }
    
    
    var body: some View {
        NavigationStack{
            Group{
                if receipts.isEmpty {
                    emptyState
                }else{
                    receiptList
                }
            }
            .navigationTitle("Fişler")
            .navigationDestination(for: Receipt.self) { receipt in
                ReceiptDetailView(receipt: receipt)
            }
            .background(Color(.systemGroupedBackground))
            .fullScreenCover(isPresented: $showCamera){
                DocumentScannerView(
                    onScan: {images in
                        selectedImage = images.first
                        showCamera = false
                    },
                    onCancel: {showCamera = false},
                    onError: {
                        showCamera = false
                        showScanError = true
                    }
                )
                
                
                .ignoresSafeArea()
            }
            .photosPicker(isPresented: $showGallery, selection: $selectedItem,matching: .images)
            .onChange(of:selectedItem){//selectedItem değeri değiştiği zaman haber verir.
                //Fotoğraf data olarak yüklenir.Daha sonra resme çevrilir daha sonra ekranda gösterilen değişkene ata.
                Task{
                    if let data = try? await selectedItem?.loadTransferable(type: Data.self) , let image = UIImage(data: data) {
                        selectedImage = image
                    }
                    selectedItem = nil
                }
            }
            .onChange(of:selectedImage){
                
                Task{
                    guard let image = selectedImage else {return}
                    defer { selectedImage = nil }
                    do{
                        
                        let pieces = try await ReceiptTextRecognizer().recognizeText(in: image)
                        let parser = ReceiptParser()
                        let lines = parser.buildRows(from: pieces)
                        
                        
#if DEBUG
                        parser.printDebugReport(rows: lines)
#endif
                        
                        switch parser.classify(lines) {
                        case .notAReceipt:
                            showNotAReceipt = true
                        case .receipt(let newDraft):
                            draft = newDraft
                        }
                    }
                    catch{
                        showScanError = true
                    }
                }
            }
            .alert("Fiş Bulunamadı", isPresented: $showNotAReceipt){
                Button("Tamam",role:.cancel) {}
            }message:{
                Text("Fişi düz bir yüzeye koyup iyi ışıkta tekrar tarayın.")
            }
            .alert("Fiş okunmadı",isPresented:$showScanError){
                Button("Tamam",role:.cancel){}
            }message: {
                Text("Bir sorun oluştu. Lütfen tekrar dene.")
            }
            .alert("Kamera izni kapalı", isPresented: $showCameraDenied){
                Button("Ayarlar'ı Aç"){
                    if let url = URL(string:UIApplication.openSettingsURLString){openURL(url)}
                    
                }
                Button("Galeriden Seç"){showGallery = true}
                Button("Vazgeç",role:.cancel){}
                
            }message:{
                Text("Fiş taramak için kameraya izin vermen gerekiyor.İstersen galeriden bir fotoğraf da seçebilirsin.")
            }
            .sheet(item: $draft){receipt in
                ReceiptReviewView(receipt: receipt, onSave: {savedReceipt in
                    modelContext.insert(savedReceipt.makeReceipt())
                    try? modelContext.save()
                    draft = nil
                }, onCancel: {
                    draft = nil
                })
            }
            .overlay(alignment: .bottomTrailing) {
                Menu {
                    Button("Galeriden Seç",systemImage: "photo.on.rectangle"){
                        showGallery = true
                    }
                } label: {
                    Image(systemName: "doc.text.viewfinder")
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(width: 56, height: 56)
                        .background {
                            Circle()
                                .fill(Color(.systemGreen))
                                .shadow(color: .black.opacity(0.2), radius: 6, y: 3)
                        }
                } primaryAction: {
                    startCamera()
                }
                .accessibilityLabel("Fiş tara")
                .padding()
            }
            
        }
        
    }
    
    private var receiptList: some View {
        ScrollView{
            VStack (alignment:.leading,spacing: 12){
                SummaryCard(date: .now, totalExpenditure: monthTotal, receiptCount: thisMonthReceipts.count)
                receiptSection("Bu Hafta", thisWeekReceipts)
                receiptSection("Geçen Hafta", lastWeekReceipts)
                receiptSection("Daha eski",olderReceipts)
            }
            .padding(.horizontal)
        }
    }
    
    private var emptyState: some View{
        ContentUnavailableView{
            Label("Henüz fiş yok", systemImage: "receipt")
        }description: {
            Text("İlk fişini tara , harcamaların burada görünsün.")
        } actions: {
            Menu {
                Button("Galeriden Seç",systemImage: "photo.on.rectangle"){
                    showGallery = true
                }
            } label: {
                HStack {
                    Image(systemName: "camera.viewfinder")
                    Text("Fiş tara")
                }
                .tint(Color(.black))
                .padding()
                .bold()
                .font(.headline)
                .frame(maxHeight: 50)
                .background(Color(.systemGreen), in: RoundedRectangle(cornerRadius: 20))
            } primaryAction: {
                startCamera()
            }
        }
    }
    
}


@ViewBuilder
private func receiptSection(_ title: String, _ list: [Receipt]) -> some View {
    if !list.isEmpty {
        HStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 2)
                .fill(Color.green)
                .frame(width: 4, height: 18)
            Text(title)
                .font(.title3.bold())
        }
        .padding(.top, 8)
        ReceiptSummary(receipts: list)
    }
}


#Preview {
    ReceiptListView().modelContainer(PreviewData.makeContainer())
}







