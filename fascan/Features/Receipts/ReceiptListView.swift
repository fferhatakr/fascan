//
//  ReceiptListView.swift
//  fascan
//
//  Created by Ferhat on 2.11.2026.
//

import SwiftUI
import PhotosUI

struct ReceiptListView: View {
    @State private var isShowingDialog: Bool = false
    @State private var showCamera: Bool = false
    @State private var showGallery = false
    
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedPhoto: Image?
    @State private var selectedImage:UIImage?
    
    let receipts: [String] = []
    
    func loadImage(){
        Task {
            guard let imageData = try await selectedItem?.loadTransferable(type: Data.self) else {return}
            guard let inputImage = UIImage(data: imageData) else {return}
            
            await MainActor.run {
                selectedImage = inputImage
                selectedPhoto = Image(uiImage: inputImage)
            }
        }
    }
    
    var body: some View {
        NavigationStack{
            Group{
                if let selectedImage {
                    Image(uiImage: selectedImage).resizable().scaledToFit()
                }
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
                            
                            //Fişleri for döngüsü ile tarih sıralamasına göre sıralayan tek tek koymak gerek.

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
        .onChange(of:selectedItem, loadImage)
    }
}


#Preview {
    ReceiptListView()
}






