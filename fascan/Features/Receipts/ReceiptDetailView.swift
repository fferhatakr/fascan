//
//  ReceiptDetailView.swift
//  fascan
//
//  Created by Ferhat on 10.12.2026.
//

import SwiftUI



struct ReceiptDetailView: View {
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
                    Text("\(receipt.items.count) kalem").foregroundStyle(.secondary)
                }
            }.listRowBackground(Color.clear)
            Section("Kalemler") {
                ForEach(sortedItems){item in
                    HStack{
                        Text(item.name).monospaced(true)
                        Spacer()
                        Text("\(item.price.formatted(.currency(code: "TRY")))")
                    }
                }
            }
            Section{
                Button("Fişi Düzenle", role: .confirm){
                    //11.Adımda gelicek
                }
                Button("Fişi sil", role: .destructive){
                    //11.Adımda gelicek
                }
            }
        }
    }
    
}

#Preview {
    NavigationStack { ReceiptDetailView(receipt: Receipt.samples[0]) } }
