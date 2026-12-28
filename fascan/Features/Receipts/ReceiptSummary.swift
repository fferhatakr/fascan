//
//  ReceiptRow.swift
//  fascan
//
//  Created by Ferhat on 2.11.2026.
//

import SwiftUI




struct ReceiptSummary : View {
    let receipts: [Receipt]
    var body: some View {
        VStack{
            ForEach(receipts){ receipt in
                NavigationLink(value: receipt){
                    VStack(spacing:0){
                        HStack(alignment:.center,spacing: 12){
                            VStack(spacing: 0) {
                                Text(receipt.date.formatted(.dateTime.day()))
                                    .font(.title3.bold())
                                Text(receipt.date.formatted(.dateTime.month(.abbreviated).locale(Locale(identifier: "tr_TR"))))
                                    .font(.caption).foregroundStyle(Color.secondary)
                            }
                            .foregroundStyle(Color.primary)
                            .frame(width: 48, height: 48)
                            .background(Color(.systemGray6), in: RoundedRectangle(cornerRadius: 12))
                            VStack(alignment:.leading,spacing: 4){
                                Text(receipt.storeName)
                                    .font(.system(size: 18,weight: .medium))
                                    .foregroundColor(.primary)
                                Text("\(receipt.items.filter {$0.price > 0}.count) kalem")
                                    .font(.system(size: 14, weight: .regular))
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            HStack(spacing:6){
                                Text(receipt.amount.formatted(.currency(code: "TRY")))
                                    .font(.system(size: 18,weight: .medium))
                                    .foregroundColor(.primary)
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 14,weight: .semibold))
                                    .foregroundColor(Color(.systemGray3))
                            }
                            
                        }
                        .padding(.vertical,14)
                        .padding(.horizontal,16)
                        .contentShape(Rectangle())
                        
                        if receipt.id != receipts.last?.id {
                            Divider().padding(.horizontal)
                        }
                    }
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 4)
    }
}

#Preview {
    ReceiptSummary(receipts: Receipt.samples)
}
