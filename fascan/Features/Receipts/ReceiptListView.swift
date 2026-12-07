//
//  ReceiptListView.swift
//  fascan
//
//  Created by Ferhat on 2.11.2026.
//

import SwiftUI
import PhotosUI
import Vision
struct ReceiptListView: View {
    @State private var isShowingDialog: Bool = false
    @State private var showCamera: Bool = false
    @State private var showGallery = false
    
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedPhoto: Image?
    @State private var selectedImage:UIImage?
    
    @State private var receipts = Receipt.samples
    @State private var draft: Receipt?

    var body: some View {
        NavigationStack{
            ScrollView {
                Group{
                    if receipts.isEmpty {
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
                    }else{
                        ScrollView{
                            VStack (alignment:.leading,spacing: 12){
                                
                                ReceiptSummary(receipts: receipts)
                                Spacer()
                            }
                            .padding(.horizontal)
                        }
                    }
                }.navigationTitle("Fişler")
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
                        let lines = try await ReceiptTextRecognizer().recognizeText(in: image)
                        print("Toplam \(lines.count) satır")
                        
                        for (index,line) in lines.enumerated() {
                            print("\(index + 1). satır: \(line)")
                            
                        }
                        draft = Receipt.samples[0]
                    }
                    catch{
                        print(error)
                    }
                }
            }
        }
        .sheet(item: $draft){receipt in
            ReceiptReviewView(receipt: receipt, onSave: {savedReceipt in
                receipts.append(savedReceipt)
                draft = nil
            }, onCancel: {
                draft = nil
            })
        }
        .overlay(alignment:.bottomTrailing){
            Button{
                showGallery = true
                
            }label:{
                Image(systemName: "camera.fill")
                    .font(.title2)
                    .foregroundStyle(Color(.black))
                    .frame(width:50,height: 50)
                    .background(Color(.systemGreen),in: Circle())
                    
            }
            .padding()
        }
        
    }
    
}

#Preview {
    ReceiptListView()
}






