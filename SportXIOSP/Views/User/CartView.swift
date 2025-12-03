//
//  CartView.swift
//  SportXIOSP
//

import SwiftUI

struct CartView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var cartViewModel = CartViewModel.shared     
    @State private var showingCheckout = false
    
    var body: some View {
        NavigationView {
            VStack {
                if cartViewModel.cartItems.isEmpty {
                    VStack {
                        Image(systemName: "cart")
                            .font(.system(size: 80))
                            .foregroundColor(.gray)
                        Text("Your cart is empty")
                            .font(.title2)
                            .foregroundColor(.gray)
                        Text("Browse our marketplace and add some items!")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .padding()
                } else {
                    List {
                        ForEach(cartViewModel.cartItems) { cartItem in
                            CartItemView(cartItem: cartItem)
                        }
                        .onDelete(perform: removeFromCart)
                        
                        Section {
                            HStack {
                                Text("Total")
                                    .font(.headline)
                                Spacer()
                                Text("$\(cartViewModel.cartTotal, specifier: "%.2f")")
                                    .font(.headline)
                                    .foregroundColor(.green)
                            }
                        }
                    }
                    .listStyle(InsetGroupedListStyle())
                    
                    Button("Proceed to Checkout") {
                        showingCheckout = true
                    }
                    .buttonStyle(.borderedProminent)
                    .padding()
                }
            }
            .navigationTitle("Shopping Cart")
            .toolbar {
                if !cartViewModel.cartItems.isEmpty {
                    EditButton()
                }
            }
            .sheet(isPresented: $showingCheckout) {
                CheckoutView()
            }
            .onAppear {
                // Load cart when view appears
                if let userId = authViewModel.currentUser?.id {
                    cartViewModel.loadCart(userId: userId)
                    print("🛒 CartView loaded cart with \(cartViewModel.cartItems.count) items")
                }
            }
        }
    }
    
    private func removeFromCart(at offsets: IndexSet) {
        offsets.forEach { index in
            let cartItem = cartViewModel.cartItems[index]
            if let userId = authViewModel.currentUser?.id {
                cartViewModel.removeFromCart(itemId: cartItem.itemId, userId: userId)
            }
        }
    }
}

#Preview {
    CartView()
        .environmentObject(AuthViewModel())
}
