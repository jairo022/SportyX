//
//  SportItem.swift
//  SportXIOSP
//
//  Created by Jairo Manuel Francisco Gil on 2025-11-04.
//

import Foundation

struct SportItem: Identifiable, Codable {
    let id: String
    let name: String
    let description: String
    let price: Double
    let category: String
    let imageUrl: String
    var stock: Int
    var isAvailable: Bool
    let createdAt: Date
}

