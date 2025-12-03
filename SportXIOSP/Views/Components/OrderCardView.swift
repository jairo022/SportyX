//
//  OrderCardView.swift
//  SportXIOSP
//
//  Created by Jairo Manuel Francisco Gil on 2025-11-09.
//


import SwiftUI

struct OrderCardView: View {
    let order: Order
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Order #\(order.id.prefix(8))")
                        .font(.headline)
                    
                    Text("\(order.items.count) items")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(order.status.rawValue.capitalized)
                        .font(.caption)
                        .fontWeight(.medium)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(statusColor.opacity(0.2))
                        .foregroundColor(statusColor)
                        .cornerRadius(4)
                    
                    Text("$\(order.totalAmount, specifier: "%.2f")")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.green)
                }
            }
            
            // Order Date
            Text("Ordered on \(formattedDate)")
                .font(.caption)
                .foregroundColor(.secondary)
            
            // Items Preview
            if !order.items.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(order.items.prefix(2)) { item in
                        HStack {
                            Text("• \(item.name)")
                                .font(.caption)
                            Spacer()
                            Text("Qty: \(item.quantity)")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    if order.items.count > 2 {
                        Text("+ \(order.items.count - 2) more items")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.top, 4)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
    
    private var statusColor: Color {
        switch order.status {
        case .pending: return .orange
        case .confirmed: return .blue
        case .shipped: return .purple
        case .delivered: return .green
        case .cancelled: return .red
        }
    }
    
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: order.createdAt)
    }
}

#Preview {
    OrderCardView(order: Order(
        id: "ORD-123456",
        userId: "user123",
        items: [
            CartItem(
                id: "1",
                itemId: "123",
                name: "Professional Basketball",
                price: 29.99,
                imageUrl: "https://example.com/ball.jpg",
                quantity: 1
            ),
            CartItem(
                id: "2",
                itemId: "456",
                name: "Running Shoes",
                price: 89.99,
                imageUrl: "https://example.com/shoes.jpg",
                quantity: 1
            )
        ],
        totalAmount: 119.98,
        status: .pending,
        createdAt: Date()
    ))
}

#Preview("Delivered Order") {
    OrderCardView(order: Order(
        id: "ORD-789012",
        userId: "user456",
        items: [
            CartItem(
                id: "3",
                itemId: "789",
                name: "Tennis Racket",
                price: 129.99,
                imageUrl: "https://example.com/racket.jpg",
                quantity: 1
            )
        ],
        totalAmount: 129.99,
        status: .delivered,
        createdAt: Date().addingTimeInterval(-86400 * 2) // 2 days ago
    ))
}
