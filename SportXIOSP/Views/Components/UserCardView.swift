//
//  UserCardView.swift
//  SportXIOSP
//
//  Created by Jairo Manuel Francisco Gil on 2025-11-09.
//

import SwiftUI

struct UserCardView: View {
    let user: User
    
    var body: some View {
        HStack(spacing: 12) {
            // User Avatar
            Image(systemName: "person.circle.fill")
                .font(.system(size: 40))
                .foregroundColor(user.role == .admin ? .blue : .gray)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(user.fullName)
                    .font(.headline)
                
                Text(user.email)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                // Role and Status Badges
                HStack(spacing: 6) {
                    Text(user.role.rawValue.capitalized)
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(roleColor.opacity(0.2))
                        .foregroundColor(roleColor)
                        .cornerRadius(4)
                    
                    if !user.isActive {
                        Text("Inactive")
                            .font(.caption2)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.red.opacity(0.2))
                            .foregroundColor(.red)
                            .cornerRadius(4)
                    }
                }
            }
            
            Spacer()
            
            // Join Date
            VStack(alignment: .trailing) {
                Text("Member since")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                
                Text(formattedDate)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
        .opacity(user.isActive ? 1.0 : 0.6)
    }
    
    private var roleColor: Color {
        user.role == .admin ? .blue : .green
    }
    
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter.string(from: user.createdAt)
    }
}

#Preview {
    UserCardView(user: User(
        id: "1",
        email: "admin@sportx.com",
        fullName: "Admin User",
        role: .admin,
        cart: [],
        createdAt: Date(),
        isActive: true
    ))
}

#Preview("Regular User") {
    UserCardView(user: User(
        id: "2",
        email: "john.doe@example.com",
        fullName: "John Doe",
        role: .user,
        cart: [],
        createdAt: Date().addingTimeInterval(-86400 * 30), // 30 days ago
        isActive: true
    ))
}

#Preview("Inactive User") {
    UserCardView(user: User(
        id: "3",
        email: "jane.smith@example.com",
        fullName: "Jane Smith",
        role: .user,
        cart: [],
        createdAt: Date().addingTimeInterval(-86400 * 60), // 60 days ago
        isActive: false
    ))
}
