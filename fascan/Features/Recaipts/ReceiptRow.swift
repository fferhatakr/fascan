//
//  ReceiptRow.swift
//  fascan
//
//  Created by Ferhat on 2.11.2026.
//

import SwiftUI




struct RecaiptSummary : View {
    let expenses = [
        Recaipt(storeName: "Migros", date: .now, itemCount: 7, amount: "₺642,75"),
        Recaipt(storeName: "BİM", date: .now, itemCount: 5, amount: "₺218,40"),
        Recaipt(storeName: "A101", date: .now, itemCount: 3, amount: "₺95,90")
        ]
    var body: some View {
        VStack{
            ForEach(expenses){ expense in
                NavigationLink(value: expense){
                    VStack(spacing:0){
                        HStack(alignment:.center){
                            VStack(alignment:.leading,spacing: 4){
                                Text(expense.storeName)
                                    .font(.system(size: 18,weight: .medium))
                                    .foregroundColor(.primary)
                                Text("\(expense.date.formatted(.dateTime.day().month(.wide))) • \(expense.itemCount) kalem")
                                    .font(.system(size: 14, weight: .regular))
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            HStack(spacing:6){
                                Text(expense.amount)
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
                        
                        if expense.id != expenses.last?.id {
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
    RecaiptSummary()
}
