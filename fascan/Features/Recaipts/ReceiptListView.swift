//
//  ReceiptListView.swift
//  fascan
//
//  Created by Ferhat on 2.11.2026.
//

import SwiftUI

struct ReceiptListView: View {
    var body: some View {
        NavigationStack{
            ScrollView{
                VStack (alignment:.leading,spacing: 12){
                    SummaryCard(date: .now,totalExpenditure: 4500,totalReceipt: 12)
                    Text("Bu Hafta")
                        .font(.subheadline).bold()
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)
                        .padding(.horizontal)
                    RecaiptSummary()
                    Text("Geçen Hafta")
                        .font(.subheadline).bold()
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)
                        .padding(.horizontal)
                    RecaiptSummary()
                    Spacer()
                }.navigationTitle(Text("Fişler"))
                    .padding(.horizontal)
            }.background(Color(.systemGroupedBackground))
                
        }
    }
}


#Preview {
    ReceiptListView()
}






