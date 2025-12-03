//
//  ItemRowView.swift
//  SportXIOSP
//
//  Created by Jairo Manuel Francisco Gil on 2025-11-09.
//
import SwiftUI

struct ItemRowView: View {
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
            .frame(width: 60, height: 60)
            .cornerRadius(8)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name)
                    .font(.headline)
                    .lineLimit(1)
                
                Text(item.category)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(4)
                
                Text("$\(item.price, specifier: "%.2f")")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.green)
            }
            
            Spacer()
            
            VStack(alignment: .trailing) {
                Text("Stock: \(item.stock)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if item.stock == 0 {
                    Text("Out of Stock")
                        .font(.caption2)
                        .foregroundColor(.red)
                        .padding(4)
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(4)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    ItemRowView(item: SportItem(
        id: "1",
        name: "Professional Basketball",
        description: "Official size basketball for professional games",
        price: 29.99,
        category: "Basketball",
        imageUrl: "https://example.com/ball.jpg",
        stock: 10,
        isAvailable: true,
        createdAt: Date()
    ))
}

#Preview("Out of Stock") {
    ItemRowView(item: SportItem(
        id: "2",
        name: "Running Shoes",
        description: "Lightweight running shoes",
        price: 89.99,
        category: "Running",
        imageUrl: "",
        stock: 0,
        isAvailable: true,
        createdAt: Date()
    ))
}
