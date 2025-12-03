//
//  CartViewModel.swift
//  SportXIOSP
//
//  Created by Jairo Manuel Francisco Gil on 2025-11-04.
//

import Foundation
import Combine
import FirebaseFirestore
import FirebaseAuth

class CartViewModel: ObservableObject {
    @Published var cartItems: [CartItem] = [] {
        didSet {
            print("🔄 CartViewModel: cartItems changed to \(cartItems.count) items")
            print("🔄 Items: \(cartItems.map { "\($0.name) x\($0.quantity)" })")
            // Force UI update
            DispatchQueue.main.async {
                self.objectWillChange.send()
            }
        }
    }
    @Published var isLoading = false
    
    private let db = Firestore.firestore()
    static let shared = CartViewModel()
    
    private init() {
        print("🔄 CartViewModel initialized as singleton")
    }
    
    // MARK: - Cart Operations
    
    // Add item to cart
    func addToCart(item: SportItem, userId: String) {
        print("🛒 addToCart called for: \(item.name), user: \(userId)")
        
        // Check if item already exists in cart
        if let existingIndex = cartItems.firstIndex(where: { $0.itemId == item.id }) {
            // Increase quantity if item exists
            cartItems[existingIndex].quantity += 1
            print("📈 Increased quantity for: \(item.name)")
        } else {
            // Add new item to cart
            let cartItem = CartItem(
                id: UUID().uuidString,
                itemId: item.id,
                name: item.name,
                price: item.price,
                imageUrl: item.imageUrl,
                quantity: 1
            )
            cartItems.append(cartItem)
            print("🆕 Added new item: \(item.name)")
        }
        
        // Update Firestore
        updateUserCartInFirestore(userId: userId)
        
        print("✅ Added to cart: \(item.name). Total items: \(cartItems.count)")
        
        // Debug: Print current cart state
        printCurrentCartState()
    }
    
    // Remove item from cart
    func removeFromCart(itemId: String, userId: String) {
        print("🗑️ removeFromCart called for itemId: \(itemId)")
        cartItems.removeAll { $0.itemId == itemId }
        updateUserCartInFirestore(userId: userId)
        printCurrentCartState()
    }
    
    // Update item quantity
    func updateQuantity(for itemId: String, newQuantity: Int, userId: String) {
        print("📊 updateQuantity called for itemId: \(itemId), newQuantity: \(newQuantity)")
        if let index = cartItems.firstIndex(where: { $0.itemId == itemId }) {
            if newQuantity <= 0 {
                cartItems.remove(at: index)
                print("❌ Removed item from cart")
            } else {
                cartItems[index].quantity = newQuantity
                print("📈 Updated quantity to: \(newQuantity)")
            }
            updateUserCartInFirestore(userId: userId)
        } else {
            print("⚠️ Item not found in cart: \(itemId)")
        }
        printCurrentCartState()
    }
    
    // Clear entire cart
    func clearCart(userId: String) {
        print("🧹 clearCart called")
        cartItems.removeAll()
        updateUserCartInFirestore(userId: userId)
        printCurrentCartState()
    }
    
    // MARK: - Firestore Operations
    
  
    func loadCart(userId: String) {
        print("📥 loadCart called for user: \(userId)")
        isLoading = true
        
        db.collection("users").document(userId).getDocument { snapshot, error in
            self.isLoading = false
            
            if let error = error {
                print("❌ Error loading cart from Firestore: \(error.localizedDescription)")
                return
            }
            
            guard let document = snapshot, document.exists else {
                print("❌ User document doesn't exist")
                self.cartItems = []
                return
            }
            
            guard let data = document.data(),
                  let cartData = data["cart"] as? [[String: Any]] else {
                print("ℹ️ No cart data found or cart is empty")
                self.cartItems = []
                return
            }
            
            print("📥 Raw cart data from Firestore: \(cartData)")
            
            let loadedItems = cartData.compactMap { itemData -> CartItem? in
                guard let id = itemData["id"] as? String,
                      let itemId = itemData["itemId"] as? String,
                      let name = itemData["name"] as? String,
                      let price = itemData["price"] as? Double,
                      let imageUrl = itemData["imageUrl"] as? String,
                      let quantity = itemData["quantity"] as? Int else {
                    print("⚠️ Failed to parse cart item: \(itemData)")
                    return nil
                }
                
                return CartItem(
                    id: id,
                    itemId: itemId,
                    name: name,
                    price: price,
                    imageUrl: imageUrl,
                    quantity: quantity
                )
            }
            
            print("✅ Successfully loaded \(loadedItems.count) items from Firestore")
            self.cartItems = loadedItems
            
            // Printing loaded items for debugging
            self.printCurrentCartState()
        }
    }
    
 
    private func updateUserCartInFirestore(userId: String) {
        print("💾 Saving cart to Firestore for user: \(userId)")
        
        // Converting cart items to Firestore-compatible format
        let cartData = cartItems.map { cartItem in
            return [
                "id": cartItem.id,
                "itemId": cartItem.itemId,
                "name": cartItem.name,
                "price": cartItem.price,
                "imageUrl": cartItem.imageUrl,
                "quantity": cartItem.quantity
            ]
        }
        
        print("💾 Cart data to save: \(cartData)")
        
        db.collection("users").document(userId).updateData([
            "cart": cartData
        ]) { error in
            if let error = error {
                print("❌ Error updating cart in Firestore: \(error.localizedDescription)")
            } else {
                print("✅ Cart successfully updated in Firestore with \(cartData.count) items")
            }
        }
    }
    
    // MARK: - Debugging Helpers
    
    private func printCurrentCartState() {
        print("=== CART STATE ===")
        print("Total items: \(cartItems.count)")
        print("Total quantity: \(itemCount)")
        print("Total price: $\(String(format: "%.2f", totalPrice))")
        if cartItems.isEmpty {
            print("Cart is EMPTY")
        } else {
            for (index, item) in cartItems.enumerated() {
                let subtotal = item.price * Double(item.quantity)
                print("\(index + 1). \(item.name) x\(item.quantity) - $\(String(format: "%.2f", subtotal))")
            }
        }
        print("==================")
    }
    
   
    func forceRefresh(userId: String) {
        print("🔄 Force refreshing cart...")
        loadCart(userId: userId)
    }
    
    
    var totalPrice: Double {
        cartItems.reduce(0) { $0 + ($1.price * Double($1.quantity)) }
    }
    

    var cartTotal: Double {
        totalPrice
    }
    
 
    var isCartEmpty: Bool {
        cartItems.isEmpty
    }
    
    
    var itemCount: Int {
        cartItems.reduce(0) { $0 + $1.quantity }
    }
}
