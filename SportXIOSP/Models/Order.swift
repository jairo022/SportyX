//
//  Order.swift
//  SportXIOSP
//
//  Created by Jairo Manuel Francisco Gil on 2025-11-04.
//

import Foundation

struct Order: Identifiable, Codable {
    let id: String
    let userId: String
    let items: [CartItem]
    let totalAmount: Double
    var status: OrderStatus
    let createdAt: Date
    
    enum OrderStatus: String, Codable {
        case pending = "pending"
        case confirmed = "confirmed"
        case shipped = "shipped"
        case delivered = "delivered"
        case cancelled = "cancelled"
    }
}
