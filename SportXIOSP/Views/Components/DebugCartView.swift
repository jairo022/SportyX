//
//  DebugCartView.swift
//  SportXIOSP
//
//  Created by Jairo Manuel Francisco Gil on 2025-11-26.
//


import SwiftUI
import FirebaseAuth

struct DebugCartView: View {
    @StateObject private var cartViewModel = CartViewModel.shared
    
    var body: some View {
        VStack {
            Text("DEBUG CART VIEW")
                .font(.title)
                .foregroundColor(.red)
            
            Text("Cart Items Count: \(cartViewModel.cartItems.count)")
                .font(.headline)
            
            Text("Is Loading: \(cartViewModel.isLoading ? "Yes" : "No")")
            
            if cartViewModel.cartItems.isEmpty {
                Text("Cart is EMPTY")
                    .foregroundColor(.red)
                    .padding()
            } else {
                List(cartViewModel.cartItems) { item in
                    VStack(alignment: .leading) {
                        Text(item.name)
                            .font(.headline)
                        Text("Quantity: \(item.quantity)")
                        Text("Price: $\(item.price, specifier: "%.2f")")
                    }
                }
            }
            
            Button("Force Refresh") {
                if let userId = Auth.auth().currentUser?.uid {
                    cartViewModel.loadCart(userId: userId)
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}

#Preview {
    DebugCartView()
}
