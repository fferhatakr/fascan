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
            SpendingView()
                .tabItem{Label("Harcama",systemImage: "chart.bar")}
            SettingsView()
                .tabItem{Label("Ayarlar",systemImage: "gear")}
        }
    }
}



#Preview {
    MainTabView()
}
