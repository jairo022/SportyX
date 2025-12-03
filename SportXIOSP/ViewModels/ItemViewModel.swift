//
//  ItemViewModel.swift
//  SportXIOSP
//
//  Created by Jairo Manuel Francisco Gil on 2025-11-04.
//


import Foundation
import Combine
import FirebaseFirestore

class ItemViewModel: ObservableObject {
    @Published var items: [SportItem] = []
    @Published var cartItems: [CartItem] = []
    @Published var isLoading = false
    
    private let db = Firestore.firestore()
    
    
    func fetchAllItems() {
        isLoading = true
        db.collection("sports-items")
            .whereField("isAvailable", isEqualTo: true)
            .order(by: "createdAt", descending: true)
            .addSnapshotListener { querySnapshot, error in
                self.isLoading = false
                guard let documents = querySnapshot?.documents else {
                    print("Error fetching items: \(error?.localizedDescription ?? "Unknown error")")
                    return
                }
                self.items = documents.compactMap { try? $0.data(as: SportItem.self) }
            }
    }
    
    // Add item to cart
    func addToCart(item: SportItem, userId: String) {
        let cartItem = CartItem(
            id: UUID().uuidString,
            itemId: item.id,
            name: item.name,
            price: item.price,
            imageUrl: item.imageUrl,
            quantity: 1
        )
        
        
        db.collection("users").document(userId).updateData([
            "cart": FieldValue.arrayUnion([cartItem.id])
        ])
        
        // Add to local cart
        cartItems.append(cartItem)
    }
    
    // Remove item from cart
    func removeFromCart(itemId: String, userId: String) {
        cartItems.removeAll { $0.itemId == itemId }
        
        db.collection("users").document(userId).updateData([
            "cart": FieldValue.arrayRemove([itemId])
        ])
    }
    
    // Update cart item quantity
    func updateCartItemQuantity(itemId: String, newQuantity: Int) {
        if let index = cartItems.firstIndex(where: { $0.itemId == itemId }) {
            cartItems[index].quantity = newQuantity
        }
    }
    
    // Admin: Add new item
    func addItem(_ item: SportItem) {
        do {
            try db.collection("sports-items").document(item.id).setData(from: item)
        } catch {
            print("Error adding item: \(error)")
        }
    }
    
    // Admin: Update item
    func updateItem(_ item: SportItem) {
        do {
            try db.collection("sports-items").document(item.id).setData(from: item, merge: true)
        } catch {
            print("Error updating item: \(error)")
        }
    }
    
    // Admin: Delete item
    func deleteItem(_ item: SportItem) {
        db.collection("sports-items").document(item.id).delete()
    }
    
    // Clear cart
    func clearCart(userId: String) {
        cartItems.removeAll()
        db.collection("users").document(userId).updateData([
            "cart": []
        ])
    }
    
    // Calculate total cart price
    var cartTotal: Double {
        cartItems.reduce(0) { $0 + ($1.price * Double($1.quantity)) }
    }
}
