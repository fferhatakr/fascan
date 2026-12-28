//
//  SpendingView.swift
//  fascan
//
//  Created by Ferhat on 21.12.2026.
//

import SwiftUI
import SwiftData
import Charts

struct SpendingView:View{
    @State private var selectedMonth = Date.now
    @Query private var receipts: [Receipt]
    private let turkish = Locale(identifier: "tr_TR")
    
    var monthReceipts: [Receipt] {
        receipts.filter { receipt in
            Calendar.current.isDate(receipt.date, equalTo: selectedMonth, toGranularity: .month)
        }
    }
    
    var changeText: String? {
        var thisMonthTotal:Decimal = 0
        var lastMonthTotal:Decimal = 0
        guard let lastMonth = Calendar.current.date(byAdding: .month, value: -1, to: selectedMonth) else {
            return nil
        }
        thisMonthTotal = total(in:selectedMonth)
        lastMonthTotal = total(in:lastMonth)
        
        if lastMonthTotal == 0{return nil}
        let oran = ((thisMonthTotal-lastMonthTotal ) / lastMonthTotal)
        let percent = abs(oran).formatted(.percent.precision(.fractionLength(0)).locale(turkish))

        if oran == 0 {
            return "geçen ayla aynı"
        }
        let text = oran > 0 ? "fazla" : "az"
        return "geçen aya göre \(percent) \(text)"
        
    }
    var sixMonths: [Date] {
        var months: [Date] = []
        for offset in (0...5).reversed(){
            if let month = Calendar.current.date(byAdding: .month, value: -offset, to: selectedMonth){
                months.append(month)
            }
        }
        return months
    }
    
    var topReceipts: [Receipt]{
        
        return Array(monthReceipts.sorted{$0.amount > $1.amount}.prefix(3))
    }
    
    func total(in month:Date) ->Decimal{
        var total: Decimal = 0
        let monthReceipts = receipts.filter{ receipt in
            Calendar.current.isDate(receipt.date,equalTo:month,toGranularity:.month)
        }
        for receipt in monthReceipts{
            total += receipt.amount
        }
        return total
    }
    
    
    

    var body: some View {
        NavigationStack{
            ScrollView{
                VStack(spacing: 6) {
                    Text(selectedMonth.formatted(.dateTime.month(.wide).year().locale(turkish)))
                        .font(.title3)
                        .foregroundStyle(.secondary)

                    HStack {
                        Button {
                            selectedMonth = Calendar.current.date(byAdding: .month, value: -1, to: selectedMonth) ?? selectedMonth
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.title2.weight(.semibold))
                        }

                        Spacer()

                        Text(total(in: selectedMonth), format: .currency(code: "TRY"))
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)

                        Spacer()

                        Button {
                            selectedMonth = Calendar.current.date(byAdding: .month, value: 1, to: selectedMonth) ?? selectedMonth
                        } label: {
                            Image(systemName: "chevron.right")
                                .font(.title2.weight(.semibold))
                        }
                        .disabled(Calendar.current.isDate(selectedMonth, equalTo: .now, toGranularity: .month))
                    }

                    if let changeText {
                        Text("\(monthReceipts.count) fiş · \(changeText)").foregroundStyle(.secondary)
                    } else {
                        Text("\(monthReceipts.count) fiş").foregroundStyle(.secondary)
                    }
                    Chart {
                        ForEach(sixMonths, id: \.self) { month in
                            BarMark(
                                x: .value("Ay",month.formatted(.dateTime.month(.abbreviated).locale(turkish))),
                                y: .value("Toplam", NSDecimalNumber(decimal: total(in: month)).doubleValue)
                            )
                            .foregroundStyle(Calendar.current.isDate(month,equalTo:selectedMonth,toGranularity:.month) ? Color.green : Color.green.opacity(0.3))
                            .cornerRadius(6)
                        }
                    }
                    .padding(.top, 16)

                    .chartYAxis(.hidden)
                    .chartXAxis{
                        AxisMarks {
                            _ in
                            AxisValueLabel()
                        }
                    }
                    .frame(height: 180)
                    .padding(20)
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
                    .padding(.top, 16)
                    
                    if !topReceipts.isEmpty {
                        HStack(spacing: 8) {
                            RoundedRectangle(cornerRadius: 2)
                                .fill(Color.green)
                                .frame(width: 4, height: 18)
                            Text("En Büyük Fişler")
                                .font(.title3.bold())
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 8)
                        ReceiptSummary(receipts: topReceipts)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)
               

            }.background(Color(.systemGroupedBackground))
            
            .navigationTitle("Harcama")
            .navigationDestination(for: Receipt.self , destination: { receipt in
                ReceiptDetailView(receipt:receipt)
            })
        }
    }
}



#Preview{
    SpendingView().modelContainer(PreviewData.makeContainer())
}

