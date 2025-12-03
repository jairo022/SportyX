//
//  CheckoutView.swift
//  SportXIOSP
//
//  Created by Jairo Manuel Francisco Gil on 2025-11-09.
//

import SwiftUI

struct CheckoutView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var itemViewModel = ItemViewModel()
    @StateObject private var orderViewModel = OrderViewModel()
    
    @State private var shippingAddress = ""
    @State private var paymentMethod = "Credit Card"
    @State private var showingConfirmation = false
    @State private var isLoading = false
    @State private var errorMessage = ""
    @State private var showingError = false
    
    let paymentMethods = ["Credit Card", "Debit Card", "PayPal", "Apple Pay"]
    
    var body: some View {
        NavigationView {
            ZStack {
                checkoutForm
                
                if isLoading {
                    loadingOverlay
                }
            }
            .navigationTitle("Checkout")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(leading: cancelButton)
            .alert("Order Placed", isPresented: $showingConfirmation) {
                Button("OK") {
                    dismiss()
                }
            } message: {
                Text("Your order has been placed successfully! You will receive a confirmation email shortly.")
            }
            .alert("Error", isPresented: $showingError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(errorMessage)
            }
        }
    }
    
    // MARK: - Subviews
    
    private var checkoutForm: some View {
        Form {
            orderSummarySection
            shippingInformationSection
            paymentMethodSection
            billingAddressSection
            placeOrderSection
        }
    }
    
    private var orderSummarySection: some View {
        Section("Order Summary") {
            ForEach(itemViewModel.cartItems) { item in
                HStack {
                    Text(item.name)
                        .font(.subheadline)
                    Spacer()
                    Text("$\(item.price * Double(item.quantity), specifier: "%.2f")")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
            
            HStack {
                Text("Total")
                    .font(.headline)
                Spacer()
                Text("$\(itemViewModel.cartTotal, specifier: "%.2f")")
                    .font(.headline)
                    .foregroundColor(.green)
            }
        }
    }
    
    private var shippingInformationSection: some View {
        Section("Shipping Information") {
            TextField("Full Name", text: .constant(authViewModel.currentUser?.fullName ?? ""))
                .disabled(true)
            
            TextField("Shipping Address", text: $shippingAddress, axis: .vertical)
                .lineLimit(3)
        }
    }
    
    private var paymentMethodSection: some View {
        Section("Payment Method") {
            Picker("Payment Method", selection: $paymentMethod) {
                ForEach(paymentMethods, id: \.self) { method in
                    Text(method)
                }
            }
            .pickerStyle(.segmented)
        }
    }
    
    private var billingAddressSection: some View {
        Section("Billing Address") {
            Toggle("Same as shipping address", isOn: .constant(true))
        }
    }
    
    private var placeOrderSection: some View {
        Section {
            Button("Place Order") {
                placeOrder()
            }
            .disabled(shippingAddress.isEmpty || isLoading)
            .frame(maxWidth: .infinity)
        }
    }
    
    private var cancelButton: some View {
        Button("Cancel") {
            dismiss()
        }
    }
    
    private var loadingOverlay: some View {
        ZStack {
            Color.black.opacity(0.4)
                .edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 16) {
                ProgressView()
                    .scaleEffect(1.5)
                    .tint(.white)
                
                Text("Processing Order...")
                    .font(.subheadline)
                    .foregroundColor(.white)
            }
            .padding(20)
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
    }
    
    // MARK: - Methods
    
    private func placeOrder() {
        guard let userId = authViewModel.currentUser?.id else {
            errorMessage = "Please sign in to place an order"
            showingError = true
            return
        }
        
        guard !shippingAddress.isEmpty else {
            errorMessage = "Please enter a shipping address"
            showingError = true
            return
        }
        
        isLoading = true
        
        // Simulate network delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            orderViewModel.createOrder(userId: userId, cartItems: itemViewModel.cartItems) { success in
                isLoading = false
                
                if success {
                    itemViewModel.clearCart(userId: userId)
                    showingConfirmation = true
                } else {
                    errorMessage = "Failed to place order. Please try again."
                    showingError = true
                }
            }
        }
    }
}

#Preview {
    CheckoutView()
        .environmentObject(AuthViewModel())
}

#Preview("With Cart Items") {
    let authViewModel = AuthViewModel()
    let itemViewModel = ItemViewModel()
    
    // Mock cart items
    itemViewModel.cartItems = [
        CartItem(
            id: "1",
            itemId: "123",
            name: "Professional Basketball",
            price: 29.99,
            imageUrl: "",
            quantity: 2
        ),
        CartItem(
            id: "2",
            itemId: "456",
            name: "Running Shoes",
            price: 89.99,
            imageUrl: "",
            quantity: 1
        )
    ]
    
    return CheckoutView()
        .environmentObject(authViewModel)
}
