//
//  MainTabView.swift
//  fascan
//
//  Created by Ferhat on 5.12.2026.
//

import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView{
            ReceiptListView()
                .tabItem{Label("Fişler",systemImage: "receipt")}
            Text("Yakında")
                .tabItem{Label("Harcama",systemImage: "chart.bar")}
            Text("Yakında")
                .tabItem{Label("Ayarlar",systemImage: "gear")}
        }
    }
}



#Preview {
    MainTabView()
}
