//
//  fascanApp.swift
//  fascan
//
//  Created by Ferhat on 2.11.2026.
//

import SwiftUI
import SwiftData

@main
struct fascanApp: App {
    @AppStorage("onboardingDone") var onboardingDone: Bool = false
    var body: some Scene {
        WindowGroup {
            if onboardingDone {
                MainTabView()
            }else{
                OnboardingView()
            }
        }.modelContainer(for:Receipt.self)
    }
}



