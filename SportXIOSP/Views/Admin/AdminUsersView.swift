//
//  AdminUserView.swift
//  SportXIOSP
//
//  Created by Jairo Manuel Francisco Gil on 2025-11-09.
//

import SwiftUI

struct AdminUsersView: View {
    @StateObject private var userViewModel = UserManagementViewModel()
    @State private var searchText = ""
    
    var filteredUsers: [User] {
        userViewModel.searchUsers(by: searchText)
    }
    
    var body: some View {
        NavigationView {
            VStack {
                // Stats Overview
                VStack(spacing: 16) {
                    HStack(spacing: 16) {
                        StatCard(title: "Total Users", value: "\(userViewModel.userStats.total)", color: .blue)
                        StatCard(title: "Active", value: "\(userViewModel.userStats.active)", color: .green)
                        StatCard(title: "Admins", value: "\(userViewModel.userStats.admins)", color: .orange)
                    }
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                
                if userViewModel.isLoading {
                    ProgressView("Loading users...")
                        .padding()
                } else {
                    List(filteredUsers) { user in
                        UserCardView(user: user)
                            .swipeActions(edge: .trailing) {
                                if user.role == .user {
                                    Button("Make Admin") {
                                        userViewModel.updateUserRole(userId: user.id, newRole: .admin)
                                    }
                                    .tint(.blue)
                                } else {
                                    Button("Make User") {
                                        userViewModel.updateUserRole(userId: user.id, newRole: .user)
                                    }
                                    .tint(.orange)
                                }
                                
                                if user.isActive {
                                    Button("Deactivate") {
                                        userViewModel.deactivateUser(userId: user.id)
                                    }
                                    .tint(.red)
                                } else {
                                    Button("Activate") {
                                        userViewModel.activateUser(userId: user.id)
                                    }
                                    .tint(.green)
                                }
                            }
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("User Management")
            .searchable(text: $searchText, prompt: "Search users...")
            .onAppear {
                userViewModel.fetchAllUsers()
            }
        }
    }
}

// Stat Card Component
struct StatCard: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .gray.opacity(0.2), radius: 2, x: 0, y: 1)
    }
}

#Preview {
    AdminUsersView()
}

#Preview("With Mock Users") {
    let userViewModel = UserManagementViewModel()
    userViewModel.users = [
        User(
            id: "1",
            email: "admin@sportx.com",
            fullName: "Admin User",
            role: .admin,
            cart: [],
            createdAt: Date(),
            isActive: true
        ),
        User(
            id: "2",
            email: "john@example.com",
            fullName: "John Doe",
            role: .user,
            cart: [],
            createdAt: Date().addingTimeInterval(-86400),
            isActive: true
        ),
        User(
            id: "3",
            email: "jane@example.com",
            fullName: "Jane Smith",
            role: .user,
            cart: [],
            createdAt: Date().addingTimeInterval(-172800),
            isActive: false
        )
    ]
    
    return AdminUsersView()
}
