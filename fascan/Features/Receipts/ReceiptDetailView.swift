//
//  ReceiptDetailView.swift
//  fascan
//
//  Created by Ferhat on 10.12.2026.
//

import SwiftUI
import SwiftData


struct ReceiptDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State var showDeleteConfirmation = false
    let receipt: Receipt
    
    var sortedItems: [ReceiptItem] {
        receipt.items.sorted { a,b in
            a.price > b.price
        }
    }
    
    var body: some View {
        List {
            Section {
                VStack(alignment:.leading){
                    Text("\(receipt.storeName) • \(receipt.date.formatted(.dateTime.day().month(.wide).year()))")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundStyle(.secondary)
                    Text(receipt.amount.formatted(.currency(code: "TRY"))).font(.largeTitle.bold())
                    Text("\(receipt.items.filter{$0.price > 0 }.count) kalem").foregroundStyle(.secondary)
                }
            }.listRowBackground(Color.clear)
            Section("Kalemler") {
                ForEach(sortedItems){item in
                    HStack{
                        Text(item.name).monospaced(true)
                        Spacer()
                        Text("\(item.price.formatted(.currency(code: "TRY")))")
                            .foregroundStyle(item.price < 0 ? .green : .primary)
                    }
                }
            }
            Section{
                /*
                Button("Fişi Düzenle", role: .confirm){
                    //11.Adımda gelicek
                }*/
                Button("Fişi sil", role: .destructive){
                    showDeleteConfirmation = true
                }.confirmationDialog(
                    "Silinsin mi?",
                    isPresented: $showDeleteConfirmation,
                    titleVisibility: .visible
                ){
                    Button("Sil",role: .destructive){
                        modelContext.delete(receipt)
                        dismiss()
                    }
                    Button("Vazgeç",role:.cancel){
                        showDeleteConfirmation = false
                        dismiss()
                    }
                }
            }
        }
    }
    
}

#Preview {
    ReceiptDetailView(receipt: Receipt(storeName: "SOK", date: .now, amount: 1.0, items: [])).modelContainer(PreviewData.makeContainer())
}
