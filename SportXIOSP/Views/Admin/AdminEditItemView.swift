//
//  AdminEditItem.swift
//  SportXIOSP
//
//  Created by Jairo Manuel Francisco Gil on 2025-11-09.
//

import SwiftUI

struct AdminEditItemView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var itemViewModel = ItemViewModel()
    
    let item: SportItem
    @State private var itemName: String
    @State private var description: String
    @State private var price: String
    @State private var selectedCategory: String
    @State private var stock: String
    @State private var imageUrl: String
    @State private var isAvailable: Bool
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    let categories = ["Football", "Basketball", "Running", "Tennis", "Swimming", "Yoga", "Cycling"]
    
    init(item: SportItem) {
        self.item = item
        self._itemName = State(initialValue: item.name)
        self._description = State(initialValue: item.description)
        self._price = State(initialValue: String(format: "%.2f", item.price))
        self._selectedCategory = State(initialValue: item.category)
        self._stock = State(initialValue: "\(item.stock)")
        self._imageUrl = State(initialValue: item.imageUrl)
        self._isAvailable = State(initialValue: item.isAvailable)
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Item Details")) {
                    TextField("Item Name", text: $itemName)
                    
                    TextField("Description", text: $description)
                    
                    HStack {
                        Text("Price")
                        TextField("0.00", text: $price)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    HStack {
                        Text("Stock")
                        TextField("Quantity", text: $stock)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(categories, id: \.self) { category in
                            Text(category)
                        }
                    }
                    
                    Toggle("Available for Sale", isOn: $isAvailable)
                }
                
                Section(header: Text("Product Image")) {
                    TextField("Image URL", text: $imageUrl)
                        .textInputAutocapitalization(.never)
                    
                    if !imageUrl.isEmpty {
                        AsyncImage(url: URL(string: imageUrl)) { image in
                            image
                                .resizable()
                                .scaledToFit()
                                .frame(height: 150)
                                .cornerRadius(8)
                        } placeholder: {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.gray.opacity(0.3))
                                .frame(height: 150)
                                .overlay(
                                    Text("Image Preview")
                                        .foregroundColor(.gray)
                                )
                        }
                    }
                }
                
                Section {
                    Button("Update Item") {
                        updateItem()
                    }
                    .disabled(!isFormValid)
                    .frame(maxWidth: .infinity)
                    
                    Button("Delete Item", role: .destructive) {
                        deleteItem()
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationTitle("Edit Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .alert("Success", isPresented: $showingAlert) {
                Button("OK") {
                    dismiss()
                }
            } message: {
                Text(alertMessage)
            }
        }
    }
    
    private var isFormValid: Bool {
        !itemName.isEmpty &&
        !price.isEmpty &&
        !stock.isEmpty &&
        Double(price) != nil &&
        Int(stock) != nil
    }
    
    private func updateItem() {
        guard let priceValue = Double(price),
              let stockValue = Int(stock) else { return }
        
        let updatedItem = SportItem(
            id: item.id,
            name: itemName,
            description: description,
            price: priceValue,
            category: selectedCategory,
            imageUrl: imageUrl.isEmpty ? "https://via.placeholder.com/150?text=No+Image" : imageUrl,
            stock: stockValue,
            isAvailable: isAvailable,
            createdAt: item.createdAt
        )
        
        itemViewModel.updateItem(updatedItem)
        alertMessage = "\(itemName) has been updated successfully!"
        showingAlert = true
    }
    
    private func deleteItem() {
        itemViewModel.deleteItem(item)
        alertMessage = "\(itemName) has been deleted!"
        showingAlert = true
    }
}

#Preview {
    let sampleItem = SportItem(
        id: "1",
        name: "Professional Basketball",
        description: "Official size basketball for professional games",
        price: 29.99,
        category: "Basketball",
        imageUrl: "https://via.placeholder.com/150",
        stock: 15,
        isAvailable: true,
        createdAt: Date()
    )
    
    return AdminEditItemView(item: sampleItem)
}
