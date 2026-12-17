//
//  ReceiptReviewView.swift
//  fascan
//
//  Created by Ferhat on 7.12.2026.
//

import SwiftUI

struct ReceiptReviewView: View {
    @State var receipt: ReceiptDraft
    let onSave: (ReceiptDraft) -> Void
    let onCancel: () -> Void
    
    var itemsTotal: Decimal {
        var total: Decimal = 0
        for item in receipt.items {
            total += item.price
        }
        return total
    }
    var body: some View {
        NavigationStack{
            Form {
                if itemsTotal != receipt.amount {
                    Section {
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(.orange)
                                .font(.title3)

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Toplamlar tutmuyor")
                                    .bold()
                                Text("Kalemler \(itemsTotal.formatted(.currency(code: "TRY"))), fiş toplamı \(receipt.amount.formatted(.currency(code: "TRY"))).")
                                    .font(.subheadline)
                                Text("Okunamayan bir satır olabilir.")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                        .listRowBackground(Color.orange.opacity(0.15))
                    }
                }
                Section("Fiş"){
                    LabeledContent("Mağaza"){
                        TextField("Mağaza",text: $receipt.storeName).multilineTextAlignment( .trailing)
                    }
                    DatePicker("Tarih",selection:$receipt.date,displayedComponents: .date).multilineTextAlignment( .trailing)
                    
                    LabeledContent("Toplam"){
                        TextField("Toplam", value: $receipt.amount, format: .currency(code: "TRY")).multilineTextAlignment( .trailing).keyboardType( .decimalPad)
                    }
                }
                Section{
                    ForEach($receipt.items){$item in
                        HStack{
                            TextField("Ürün Adı",text:$item.name)
                            TextField("Fiyat", value: $item.price, format: .currency(code: "TRY")).multilineTextAlignment( .trailing).keyboardType( .decimalPad)
                            
                        }
                    }
                    .onDelete{
                        indexSet in receipt.items.remove(atOffsets: indexSet)
                    }
                    Button("Kalem ekle",systemImage: "plus"){
                        receipt.items.append(ReceiptItemDraft(name:"",price:0))
                    }
                    
                } header: {
                    Text("Okunan kalemler · \(receipt.items.count)")
                    
                }footer: {
                    Text("Değerler fişten okundu. Hatalı olana dokunup düzelt, sonra kaydet.")
                }
            }
            .navigationTitle(Text("Fişi kontrol et"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar{
                ToolbarItem(placement:.cancellationAction){
                    Button("Vazgeç"){
                        onCancel()
                    }
                }
                ToolbarItem(placement:.confirmationAction){
                    Button("Kaydet"){
                        onSave(receipt)
                    }
                }
            }
        }
    }
}


#Preview {
    ReceiptReviewView(receipt: ReceiptDraft(storeName: "Sok", date: .now, amount: 1.0, items: []),onSave: { _ in },onCancel: {})
}
