//
//  SummaryCard.swift
//  fascan
//
//  Created by Ferhat on 2.11.2026.
//

import SwiftUI

struct SummaryCard: View {
    var date: Date
    var totalExpenditure: Decimal
    var receiptCount: Int
    var linearGradient = LinearGradient(
        colors: [Color.green.opacity(0.18),Color(.secondarySystemGroupedBackground)
    ],
    startPoint: .topTrailing,
    endPoint: .bottomTrailing)
    var body: some View {
        VStack(alignment:.leading,spacing: 8){
            Text("\(date.formatted(.dateTime.month(.wide).year())) • Toplam harcama")
                .font(.system(size: 14,weight: .regular))
            Text("\(totalExpenditure.formatted(.currency(code: "TRY")))")
                .font(.system(size:32,weight:.bold))
            HStack(spacing:4){
                Text("\(receiptCount) fiş").foregroundStyle(.tint)
                // TODO: Harcama sekmesi gelince "Özeti Gör" butonunu geri ekleyeceğim (v1.1)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            LinearGradient(
                colors: [Color.green.opacity(0.18), Color(.secondarySystemGroupedBackground)],
                startPoint: .topTrailing,
                endPoint: .bottomLeading
            )
            
        }
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.green.opacity(0.15), lineWidth: 1)
        )
    }
}


#Preview {
    SummaryCard(date: .now, totalExpenditure: 1200, receiptCount: 12)
}
