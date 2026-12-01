//
//  Recaipt.swift
//  fascan
//
//  Created by Ferhat on 2.11.2026.
//
import SwiftUI

struct Recaipt: Identifiable, Hashable {
    let id = UUID()
    let storeName: String
    let date: Date
    let itemCount: Int
    let amount: String
}
