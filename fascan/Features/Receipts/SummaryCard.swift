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
        .padding(.all,20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground),in:RoundedRectangle(cornerRadius: 16))
        .shadow(color: Color.primary.opacity(0.05), radius: 10, x:0, y: 4)
    }
}


#Preview {
    SummaryCard(date: .now, totalExpenditure: 1200, receiptCount: 12)
}
