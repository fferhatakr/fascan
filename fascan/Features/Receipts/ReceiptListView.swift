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
    @State private var selectedImage:UIImage?
    
    let receipts: [String] = []

    var body: some View {
        NavigationStack{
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
                            Text("Fiş Tara")
                                .tint(Color(.black))
                                .padding()
                                .bold()
                                .font(.headline)
                                .frame(maxHeight: 50)
                                .background(Color(.systemGreen),in: RoundedRectangle(cornerRadius: 20))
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
            Text("Vision Kit Eklenecek")
            Spacer()
            Button("Kapat"){showCamera = false}
        }
        .photosPicker(isPresented: $showGallery, selection: $selectedItem)
        #warning("Seçilen fotoğraf henüz yüklenmiyor")
    }
}


#Preview {
    ReceiptListView()
}






