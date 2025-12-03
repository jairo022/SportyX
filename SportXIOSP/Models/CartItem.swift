//
//  CartItem.swift
//  SportXIOSP
//
//  Created by Jairo Manuel Francisco Gil on 2025-11-04.
//

import Foundation

struct CartItem: Identifiable, Codable {
    let id: String
    let itemId: String
    let name: String
    let price: Double
    let imageUrl: String
    var quantity: Int
}
