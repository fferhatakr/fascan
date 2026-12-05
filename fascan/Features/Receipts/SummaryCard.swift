//
//  SummaryCard.swift
//  fascan
//
//  Created by Ferhat on 2.11.2026.
//

import SwiftUI

struct SummaryCard: View {
    var date: Date
    var totalExpenditure: Decimal = 0.0
    var totalReceipt: Int = 0
    var body: some View {
        VStack(alignment:.leading,spacing: 8){
            Text("\(date.formatted(.dateTime.day().month(.wide)))")
                .font(.system(size: 14,weight: .regular))
            Text("\(totalExpenditure.formatted(.currency(code: "TRY")))")
                .font(.system(size:32,weight:.bold))
            HStack(spacing:4){
                Text("\(totalReceipt) fiş").foregroundStyle(.tint)
                Text("•")
                    .foregroundColor(.secondary)
                Button(action: {
                    print("Özeti Gör'e Tıklandı")
                }){
                    Text("Özeti Gör")
                }
            }
        }
        .padding(.all,20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground),in:RoundedRectangle(cornerRadius: 16))
        .shadow(color: Color.primary.opacity(0.05), radius: 10, x:0, y: 4)
    }
}


