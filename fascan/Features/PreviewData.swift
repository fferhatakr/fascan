//
//  PreviewData.swift
//  fascan
//
//  Created by Ferhat on 17.12.2026.
//

import Foundation
import SwiftData

enum PreviewData{
    @MainActor
    static func makeContainer() -> ModelContainer{
        
        
        let container = try! ModelContainer(for:Receipt.self,configurations:ModelConfiguration(isStoredInMemoryOnly:true))
        let samples = Receipt.samples
        
        for sample in samples {
            container.mainContext.insert(sample)
        }
        return container
    }
}
