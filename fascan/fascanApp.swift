//
//  fascanApp.swift
//  fascan
//
//  Created by Ferhat on 2.11.2026.
//

import SwiftUI

@main
struct fascanApp: App {
    @AppStorage("onboardingDone") var onboardingDone: Bool = false
    var body: some Scene {
        WindowGroup {
            if onboardingDone {
                ReceiptListView()
            }else{
                ContentView()
            }
        }
    }
}



