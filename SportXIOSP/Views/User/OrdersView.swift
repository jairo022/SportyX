//
//  OrdersView.swift
//  SportXIOSP
//
//  Created by Jairo Manuel Francisco Gil on 2025-11-04.
//

import SwiftUI

struct OrdersView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var orderViewModel = OrderViewModel()
    
    var body: some View {
        NavigationView {
            VStack {
                if orderViewModel.isLoading {
                    ProgressView("Loading orders...")
                        .padding()
                } else if orderViewModel.orders.isEmpty {
                    VStack {
                        Image(systemName: "doc.text")
                            .font(.system(size: 80))
                            .foregroundColor(.gray)
                        Text("No orders yet")
                            .font(.title2)
                            .foregroundColor(.gray)
                        Text("Your orders will appear here")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .padding()
                } else {
                    List(orderViewModel.orders) { order in
                        OrderCardView(order: order)
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("My Orders")
            .onAppear {
                if let userId = authViewModel.currentUser?.id {
                    orderViewModel.fetchUserOrders(userId: userId)
                }
            }
        }
    }
}

#Preview {
    OrdersView()
        .environmentObject(AuthViewModel())
}
