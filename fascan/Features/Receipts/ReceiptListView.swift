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

struct ReceiptListView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var isShowingDialog: Bool = false
    @State private var showCamera: Bool = false
    @State private var showGallery = false
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImage:UIImage?
    @Query(sort: \Receipt.date,order: .reverse) private var receipts: [Receipt]
    @State private var draft: ReceiptDraft?
    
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
                    onCancel: {showCamera = false}
                )
                
                
                .ignoresSafeArea()
                Spacer()
                Button("Kapat"){showCamera = false}
            }
            .photosPicker(isPresented: $showGallery, selection: $selectedItem,matching: .images)
            .onChange(of:selectedItem){//selectedItem değeri değiştiği zaman haber verir.
                //Fotoğraf data olarak yüklenir.Daha sonra resme çevrilir daha sonra ekranda gösterilen değişkene ata.
                Task{
                    if let data = try? await selectedItem?.loadTransferable(type: Data.self) , let image = UIImage(data: data) {
                        selectedImage = image
                    }
                }
            }
            .onChange(of:selectedImage){
                
                Task{
                    guard let image = selectedImage else {return}
                    
                    do{
                        
                        let pieces = try await ReceiptTextRecognizer().recognizeText(in: image)
                        let parser = ReceiptParser()
                        let lines = parser.buildRows(from: pieces)
                        
                        
                        print("Toplam \(lines.count) satır")
                        
                        for (index,line) in lines.enumerated() {
                            print("\(index + 1). satır: \(line)")
                            
                        }
                        
                        draft = ReceiptDraft(
                            storeName: parser.parseStoreName(from: lines) ?? "Mağaza Adı Bulunamadı",
                            date: parser.parseDate(from: lines) ?? .now,
                            amount: parser.parseTotal(from: lines) ?? 0,
                            items: parser.parseItems(from: lines)
                        )
                    }
                    catch{
                        print(error)
                    }
                }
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
            .overlay(alignment:.bottomTrailing){
                Button{
                    isShowingDialog = true
                    
                    
                }label:{
                    Image(systemName: "camera.fill")
                        .font(.title2)
                        .foregroundStyle(Color(.white))
                        .frame(width:50,height: 50)
                        .background(Color(.systemGreen),in: Circle())
                    
                }.confirmationDialog(
                    "Fotoğraf Kaynağını Seçin",
                    isPresented: $isShowingDialog,
                    titleVisibility: .visible
                ){
                    Button("Fotoğraf Çek"){
                        showCamera = true
                    }
                    Button("Galeriden Seç"){
                        showGallery = true
                    }
                    Button("İptal",role:.cancel){
                        
                    }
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
            Button {
                isShowingDialog = true
            }
            label: {
                VStack{
                    HStack{
                        Image(systemName: "camera.viewfinder")
                        Text("Fiş tara")
                    }
                    .tint(Color(.black))
                    .padding()
                    .bold()
                    .font(.headline)
                    .frame(maxHeight: 50)
                    .background(Color(.systemGreen),in: RoundedRectangle(cornerRadius: 20))
                }
            }
            .confirmationDialog(
                "Fotoğraf Kaynağını Seçin",
                isPresented: $isShowingDialog,
                titleVisibility: .visible
            ){
                Button("Fotoğraf Çek"){
                    showCamera = true
                }
                Button("Galeriden Seç"){
                    showGallery = true
                }
                Button("İptal",role:.cancel){
                    
                }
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







