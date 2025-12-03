//
//  OrderViewModel.swift
//  SportXIOSP
//
//  Created by Jairo Manuel Francisco Gil on 2025-11-04.
//

import Foundation
import Combine
import FirebaseFirestore

class OrderViewModel: ObservableObject {
    @Published var orders: [Order] = []
    @Published var isLoading = false
    
    private let db = Firestore.firestore()
    
    // Fetch user's orders
    func fetchUserOrders(userId: String) {
        isLoading = true
        db.collection("orders")
            .whereField("userId", isEqualTo: userId)
            .order(by: "createdAt", descending: true)
            .addSnapshotListener { querySnapshot, error in
                self.isLoading = false
                guard let documents = querySnapshot?.documents else {
                    print("Error fetching orders: \(error?.localizedDescription ?? "Unknown error")")
                    return
                }
                self.orders = documents.compactMap { try? $0.data(as: Order.self) }
            }
    }
    
    // Fetch all orders (for admin)
    func fetchAllOrders() {
        isLoading = true
        db.collection("orders")
            .order(by: "createdAt", descending: true)
            .addSnapshotListener { querySnapshot, error in
                self.isLoading = false
                guard let documents = querySnapshot?.documents else { return }
                self.orders = documents.compactMap { try? $0.data(as: Order.self) }
            }
    }
    
    // Creating new order
    func createOrder(userId: String, cartItems: [CartItem], completion: @escaping (Bool) -> Void) {
        let order = Order(
            id: UUID().uuidString,
            userId: userId,
            items: cartItems,
            totalAmount: calculateTotal(cartItems: cartItems),
            status: .pending,
            createdAt: Date()
        )
        
        do {
            try db.collection("orders").document(order.id).setData(from: order)
            
            // Updating item stock
            updateItemStock(for: cartItems)
            
            completion(true)
        } catch {
            print("Error creating order: \(error)")
            completion(false)
        }
    }
    
    // Updating order status (for admin)
    func updateOrderStatus(orderId: String, newStatus: Order.OrderStatus) {
        db.collection("orders").document(orderId).updateData([
            "status": newStatus.rawValue
        ])
    }
    
    // Calculating total for order
    private func calculateTotal(cartItems: [CartItem]) -> Double {
        cartItems.reduce(0) { $0 + ($1.price * Double($1.quantity)) }
    }
    
    // Update item stock after purchase
    private func updateItemStock(for cartItems: [CartItem]) {
        // For now, it's a placeholder
        print("Updating stock for purchased items")
    }
    
   
    func cancelOrder(orderId: String) {
        updateOrderStatus(orderId: orderId, newStatus: .cancelled)
    }
}
