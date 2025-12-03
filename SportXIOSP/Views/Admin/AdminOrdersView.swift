//
//  AdminOrdersView.swift
//  SportXIOSP
//
//  Created by Jairo Manuel Francisco Gil on 2025-11-09.
//

//
//  AdminOrdersView.swift
//  SportXIOSP
//

import SwiftUI

struct AdminOrdersView: View {
    @StateObject private var orderViewModel = OrderViewModel()
    @State private var selectedStatus: Order.OrderStatus? = nil
    
    var filteredOrders: [Order] {
        if let status = selectedStatus {
            return orderViewModel.orders.filter { $0.status == status }
        } else {
            return orderViewModel.orders
        }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                // Status Filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        // All button
                        Button("All") {
                            selectedStatus = nil
                        }
                        .filterButtonStyle(isSelected: selectedStatus == nil)
                        
                        // Status buttons
                        ForEach(getAllStatusCases(), id: \.self) { status in
                            Button(status.rawValue.capitalized) {
                                selectedStatus = status
                            }
                            .filterButtonStyle(isSelected: selectedStatus == status, color: statusColor(status))
                        }
                    }
                    .padding(.horizontal)
                }
                
                if orderViewModel.isLoading {
                    ProgressView("Loading orders...")
                        .padding()
                } else if filteredOrders.isEmpty {
                    AdminEmptyStateView(
                        icon: "shippingbox",
                        title: "No Orders",
                        message: emptyStateMessage,
                        actionTitle: "Refresh",
                        action: { orderViewModel.fetchAllOrders() }
                    )
                } else {
                    List(filteredOrders) { order in
                        AdminOrderCardView(order: order)
                            .swipeActions(edge: .trailing) {
                                Menu("Update Status") {
                                    ForEach(getAllStatusCases(), id: \.self) { status in
                                        if status != order.status {
                                            Button(status.rawValue.capitalized) {
                                                orderViewModel.updateOrderStatus(orderId: order.id, newStatus: status)
                                            }
                                        }
                                    }
                                }
                                .tint(.blue)
                            }
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("All Orders")
            .onAppear {
                orderViewModel.fetchAllOrders()
            }
        }
    }
    
    private var emptyStateMessage: String {
        if let status = selectedStatus {
            return "No orders with \(status.rawValue) status"
        } else {
            return "No orders have been placed yet"
        }
    }
    
    private func getAllStatusCases() -> [Order.OrderStatus] {
        return [.pending, .confirmed, .shipped, .delivered, .cancelled]
    }
    
    private func statusColor(_ status: Order.OrderStatus) -> Color {
        switch status {
        case .pending: return .orange
        case .confirmed: return .blue
        case .shipped: return .purple
        case .delivered: return .green
        case .cancelled: return .red
        }
    }
}

// View extension for filter button style
extension View {
    func filterButtonStyle(isSelected: Bool, color: Color = .blue) -> some View {
        self
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(isSelected ? color : Color.gray.opacity(0.2))
            .foregroundColor(isSelected ? .white : .primary)
            .cornerRadius(20)
    }
}

// Admin Order Card View
struct AdminOrderCardView: View {
    let order: Order
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Order #\(order.id.prefix(8))")
                        .font(.headline)
                    
                    Text("Customer: \(order.userId.prefix(8))...")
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
            
            // Summary
            Text("\(order.items.count) items • \(formattedDate)")
                .font(.caption)
                .foregroundColor(.secondary)
            
            // Items preview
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

struct AdminEmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    let actionTitle: String
    let action: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text(title)
                .font(.title2)
                .fontWeight(.semibold)
            
            Text(message)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button(actionTitle, action: action)
                .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}

#Preview {
    AdminOrdersView()
}

#Preview("With Mock Orders") {
    let orderViewModel = OrderViewModel()
    orderViewModel.orders = [
        Order(
            id: "ORD-001",
            userId: "user123",
            items: [
                CartItem(id: "1", itemId: "item1", name: "Basketball", price: 29.99, imageUrl: "", quantity: 2),
                CartItem(id: "2", itemId: "item2", name: "Running Shoes", price: 89.99, imageUrl: "", quantity: 1)
            ],
            totalAmount: 149.97,
            status: .pending,
            createdAt: Date()
        )
    ]
    
    return AdminOrdersView()
}
