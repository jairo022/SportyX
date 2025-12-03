//
//  EmptyStateView.swift
//  SportXIOSP
//
//  Created by Jairo Manuel Francisco Gil on 2025-11-09.


import SwiftUI

struct ComponentsEmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    var actionTitle: String?
    var action: (() -> Void)?
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text(title)
                .font(.title2)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)
            
            Text(message)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            if let actionTitle = actionTitle, let action = action {
                Button(actionTitle, action: action)
                    .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    ComponentsEmptyStateView(
        icon: "cart",
        title: "Your cart is empty",
        message: "Browse our marketplace and add some items to get started!"
    )
}

#Preview("With Action") {
    ComponentsEmptyStateView(
        icon: "magnifyingglass",
        title: "No results found",
        message: "Try adjusting your search terms or filters",
        actionTitle: "Clear Search",
        action: { print("Clear search tapped") }
    )
}

#Preview("Different Icon") {
    ComponentsEmptyStateView(
        icon: "doc.text",
        title: "No orders yet",
        message: "Your orders will appear here once you make a purchase"
    )
}
