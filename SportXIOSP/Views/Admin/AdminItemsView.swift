//
//  AdminItemsView.swift
//  SportXIOSP
//
//  Created by Jairo Manuel Francisco Gil on 2025-11-09.
//


//
//  AdminItemsView.swift
//  SportXIOSP
//
//  Created by Jairo Manuel Francisco Gil on 2025-11-09.
//

import SwiftUI

struct AdminItemsView: View {
    @StateObject private var itemViewModel = ItemViewModel()
    @State private var showingAddItem = false
    @State private var searchText = ""
    @State private var selectedItem: SportItem? = nil
    @State private var showingEditSheet = false
    
    var filteredItems: [SportItem] {
        if searchText.isEmpty {
            return itemViewModel.items
        } else {
            return itemViewModel.items.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.category.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                if itemViewModel.isLoading {
                    ProgressView("Loading items...")
                        .padding()
                } else if itemViewModel.items.isEmpty {
                    EmptyStateView(
                        icon: "cube.box",
                        title: "No Items",
                        message: "Get started by adding your first product",
                        actionTitle: "Add First Item",
                        action: { showingAddItem = true }
                    )
                } else {
                    List(filteredItems) { item in
                        AdminItemRowView(item: item)
                            .swipeActions(edge: .trailing) {
                                Button("Delete", role: .destructive) {
                                    itemViewModel.deleteItem(item)
                                }
                                
                                Button("Edit") {
                                    selectedItem = item
                                    showingEditSheet = true
                                }
                                .tint(.blue)
                            }
                            .onTapGesture {
                                // allowing tap to edit
                                selectedItem = item
                                showingEditSheet = true
                            }
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("Manage Items")
            .searchable(text: $searchText, prompt: "Search items...")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddItem = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddItem) {
                AdminAddItemView()
            }
            .sheet(item: $selectedItem) { item in
                AdminEditItemView(item: item)
            }
            .onAppear {
                itemViewModel.fetchAllItems()
            }
        }
    }
}

// Admin-specific Item Row
struct AdminItemRowView: View {
    let item: SportItem
    
    var body: some View {
        HStack(spacing: 12) {
            // Item Image
            AsyncImage(url: URL(string: item.imageUrl)) { image in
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
            .cornerRadius(8)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name)
                    .font(.headline)
                
                Text(item.category)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(4)
                
                Text("$\(item.price, specifier: "%.2f")")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.green)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("Stock: \(item.stock)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                HStack {
                    Circle()
                        .fill(item.isAvailable ? Color.green : Color.red)
                        .frame(width: 8, height: 8)
                    
                    Text(item.isAvailable ? "Available" : "Unavailable")
                        .font(.caption2)
                        .foregroundColor(item.isAvailable ? .green : .red)
                }
            }
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }
}

// Empty State Component
struct EmptyStateView: View {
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
    AdminItemsView()
}

#Preview("With Mock Items") {
    let itemViewModel = ItemViewModel()
    itemViewModel.items = [
        SportItem(
            id: "1",
            name: "Professional Basketball",
            description: "Official size basketball for professional games",
            price: 29.99,
            category: "Basketball",
            imageUrl: "",
            stock: 15,
            isAvailable: true,
            createdAt: Date()
        ),
        SportItem(
            id: "2",
            name: "Running Shoes",
            description: "Lightweight running shoes with cushion technology",
            price: 89.99,
            category: "Running",
            imageUrl: "",
            stock: 8,
            isAvailable: true,
            createdAt: Date()
        ),
        SportItem(
            id: "3",
            name: "Tennis Racket",
            description: "Professional tennis racket with carbon fiber",
            price: 129.99,
            category: "Tennis",
            imageUrl: "",
            stock: 0,
            isAvailable: false,
            createdAt: Date()
        )
    ]
    
    return AdminItemsView()
}
