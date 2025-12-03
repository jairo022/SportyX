//
//  MarketplaceView.swift
//  SportXIOSP
//
//  Created by Jairo Manuel Francisco Gil on 2025-11-04.
//

import SwiftUI

struct MarketplaceView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var itemViewModel = ItemViewModel()
    @StateObject private var cartViewModel = CartViewModel.shared 
    
    @State private var searchText = ""
    @State private var selectedCategory = "All"
    @State private var showingAddToCartAlert = false
    @State private var lastAddedItem: String = ""
    
    let categories = ["All", "Football", "Basketball", "Running", "Tennis", "Swimming", "Yoga", "Cycling"]
    
    var filteredItems: [SportItem] {
        var items = itemViewModel.items
        
        // Filter by category
        if selectedCategory != "All" {
            items = items.filter { $0.category == selectedCategory }
        }
        
        // Filter by search text
        if !searchText.isEmpty {
            items = items.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.category.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return items
    }
    
    var body: some View {
        NavigationView {
            VStack {
               
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(categories, id: \.self) { category in
                            Text(category)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(selectedCategory == category ? Color.blue : Color.gray.opacity(0.2))
                                .foregroundColor(selectedCategory == category ? .white : .primary)
                                .cornerRadius(20)
                                .onTapGesture {
                                    selectedCategory = category
                                }
                        }
                    }
                    .padding(.horizontal)
                }
                
                if itemViewModel.isLoading {
                    ProgressView("Loading items...")
                        .padding()
                } else if filteredItems.isEmpty {
                    VStack {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        Text("No items found")
                            .font(.title2)
                            .foregroundColor(.gray)
                    }
                    .padding()
                } else {
                    List(filteredItems) { item in
                        ItemRowView(item: item)
                            .swipeActions(edge: .trailing) {
                                Button {
                                    addToCart(item: item)
                                } label: {
                                    Label("Add to Cart", systemImage: "cart.badge.plus")
                                }
                                .tint(.blue)
                            }
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("SportX Marketplace")
            .searchable(text: $searchText, prompt: "Search items...")
            .alert("Added to Cart", isPresented: $showingAddToCartAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("\(lastAddedItem) has been added to your cart!")
            }
            .onAppear {
                itemViewModel.fetchAllItems()
                // Load cart when view appears
                if let userId = authViewModel.currentUser?.id {
                    cartViewModel.loadCart(userId: userId)
                }
            }
        }
    }
    
    private func addToCart(item: SportItem) {
        guard let userId = authViewModel.currentUser?.id else {
            print("❌ User not logged in")
            return
        }
        
        
        cartViewModel.addToCart(item: item, userId: userId)
        lastAddedItem = item.name
        showingAddToCartAlert = true
        
        // Debug print
        print("✅ Cart now has \(cartViewModel.cartItems.count) items")
        print("✅ Cart items: \(cartViewModel.cartItems.map { $0.name })")
    }
}

#Preview {
    MarketplaceView()
        .environmentObject(AuthViewModel())
}
