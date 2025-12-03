//
//  CartItemView.swift
//  SportXIOSP
//
//  Created by Jairo Manuel Francisco Gil on 2025-11-09.
//

import SwiftUI

struct CartItemView: View {
    let cartItem: CartItem
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var cartViewModel = CartViewModel.shared 
    
    var body: some View {
        HStack(spacing: 12) {
            // Item Image
            AsyncImage(url: URL(string: cartItem.imageUrl)) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .overlay(
                        Image(systemName: "photo")
                            .foregroundColor(.gray)
                    )
            }
            .frame(width: 50, height: 50)
            .cornerRadius(6)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(cartItem.name)
                    .font(.headline)
                    .lineLimit(1)
                
                Text("$\(cartItem.price, specifier: "%.2f") each")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text("Subtotal: $\(Double(cartItem.quantity) * cartItem.price, specifier: "%.2f")")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.green)
            }
            
            Spacer()
            
            // Quantity Controls
            HStack(spacing: 12) {
                Button {
                    // Decrease quantity
                    if let userId = authViewModel.currentUser?.id {
                        let newQuantity = max(1, cartItem.quantity - 1)
                        cartViewModel.updateQuantity(for: cartItem.itemId, newQuantity: newQuantity, userId: userId)
                    }
                } label: {
                    Image(systemName: "minus.circle.fill")
                        .foregroundColor(.red)
                        .font(.title2)
                }
                .disabled(cartItem.quantity <= 1)
                
                Text("\(cartItem.quantity)")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .frame(minWidth: 20)
                
                Button {
                    // Increase quantity
                    if let userId = authViewModel.currentUser?.id {
                        cartViewModel.updateQuantity(for: cartItem.itemId, newQuantity: cartItem.quantity + 1, userId: userId)
                    }
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.green)
                        .font(.title2)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    CartItemView(cartItem: CartItem(
        id: "1",
        itemId: "123",
        name: "Professional Basketball",
        price: 29.99,
        imageUrl: "https://example.com/ball.jpg",
        quantity: 2
    ))
    .environmentObject(AuthViewModel())
}
