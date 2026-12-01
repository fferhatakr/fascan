//
//  ContentView.swift
//  fascan
//
//  Created by Ferhat on 2.11.2026.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack {
            Image(systemName: "receipt")
                .imageScale(.large)
                .foregroundStyle(.tint)
            Text("Welcome Fascan")
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
