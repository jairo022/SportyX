//
//  User.swift
//  SportXIOSP
//
//  Created by Jairo Manuel Francisco Gil on 2025-11-04.
//


import Foundation

struct User: Identifiable, Codable {
    let id: String
    let email: String
    let fullName: String
    let role: UserRole
    var cart: [CartItem]
    let createdAt: Date
    var isActive: Bool
    
    enum UserRole: String, Codable, CaseIterable {
        case admin = "admin"
        case user = "user"
    }
}
