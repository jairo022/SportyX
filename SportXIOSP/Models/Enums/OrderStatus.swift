//
//  OrderStatus.swift
//  SportXIOSP
//
//  Created by Jairo Manuel Francisco Gil on 2025-11-04.
//

import Foundation

public enum OrderStatus: String, Codable, CaseIterable {
    case pending = "Pending"
    case completed = "Completed"
    case cancelled = "Cancelled"
}
