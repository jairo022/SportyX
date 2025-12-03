//
//  AdminAddItemView.swift
//  SportXIOSP
//
//  Created by Jairo Manuel Francisco Gil on 2025-11-09.
//

//
//  AdminAddItemView.swift
//  SportXIOSP
//

import SwiftUI

struct AdminAddItemView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var itemViewModel = ItemViewModel()
    
    @State private var itemName = ""
    @State private var description = ""
    @State private var price = ""
    @State private var selectedCategory = "Football"
    @State private var stock = "1"
    @State private var imageUrl = ""
    @State private var isAvailable = true
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    let categories = ["Football", "Basketball", "Running", "Tennis", "Swimming", "Yoga", "Cycling"]
    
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
                    Button("Add to Marketplace") {
                        addItem()
                    }
                    .disabled(!isFormValid)
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationTitle("Add New Item")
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
    
    private func addItem() {
        guard let priceValue = Double(price),
              let stockValue = Int(stock) else { return }
        
        let newItem = SportItem(
            id: UUID().uuidString,
            name: itemName,
            description: description,
            price: priceValue,
            category: selectedCategory,
            imageUrl: imageUrl.isEmpty ? "https://via.placeholder.com/300?text=No+Image" : imageUrl,
            stock: stockValue,
            isAvailable: isAvailable,
            createdAt: Date()
        )
        
        itemViewModel.addItem(newItem)
        alertMessage = "\(itemName) has been added to the marketplace!"
        showingAlert = true
    }
}

#Preview {
    AdminAddItemView()
}
