//
//  SettingsView.swift
//  fascan
//
//  Created by Ferhat on 21.12.2026.
//


import SwiftUI
import SwiftData

struct SettingsView:View{
    @State private var areYouSure: Bool = false
    @Environment(\.modelContext) private var modelContext
    @Query private var receipts: [Receipt]
    var body: some View{
        NavigationStack{
            Form{
                Section(header: Text("Veri")){
                    Text("Verileri dışa aktar (CSV)")
                    Button("Tüm Fişleri Sil",role: .destructive){
                        areYouSure = true
                    }
                    .confirmationDialog("Fişler Silinecek Emin Misin?",isPresented:$areYouSure, titleVisibility: .visible,actions: {
                        Button("Sil", role: .destructive){
                            for receipt in receipts{
                                modelContext.delete(receipt)
                            }
                            try? modelContext.save()
                        }
                        Button("Vazgeç",role: .cancel){
                            
                        }
                    }, message: {
                        Text("\(receipts.count) fiş kalıcı olarak silinecek.")
                    })
                }
                Section(){
                    LabeledContent("Verilerin", value: "Sadece bu iPhone'da")
                    Text("Kamera izni")
                }header:{
                    Text("Gizlilik")
                } footer:{
                    Text("Fişlerin bu iPhone'dan hiçbir yere gitmez.")
                }
                Section(header: Text("Hakkında")){
                    LabeledContent("Sürüm", value: "1.0")
                    Text("Kaynak kod ve kararlar")
                    Text("Gizlilik politikası")
                }
            }.navigationTitle("Ayarlar")
        }
    }
}


#Preview {
    SettingsView().modelContainer(PreviewData.makeContainer())
}
