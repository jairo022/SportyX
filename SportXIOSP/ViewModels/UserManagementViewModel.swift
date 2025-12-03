//
//  UserManagementViewModel.swift
//  SportXIOSP
//
//  Created by Jairo Manuel Francisco Gil on 2025-11-04.
//

import Foundation
import Combine
import FirebaseFirestore

class UserManagementViewModel: ObservableObject {
    @Published var users: [User] = []
    @Published var isLoading = false
    
    private let db = Firestore.firestore()
    
    // Fetch all users (admin only)
    func fetchAllUsers() {
        isLoading = true
        db.collection("users")
            .order(by: "createdAt", descending: true)
            .addSnapshotListener { querySnapshot, error in
                self.isLoading = false
                guard let documents = querySnapshot?.documents else {
                    print("Error fetching users: \(error?.localizedDescription ?? "Unknown error")")
                    return
                }
                self.users = documents.compactMap { try? $0.data(as: User.self) }
            }
    }
    
    // Update user role
    func updateUserRole(userId: String, newRole: User.UserRole) {
        db.collection("users").document(userId).updateData([
            "role": newRole.rawValue
        ])
    }
    
    // Deactivate user
    func deactivateUser(userId: String) {
        db.collection("users").document(userId).updateData([
            "isActive": false
        ])
    }
    
    // Activate user
    func activateUser(userId: String) {
        db.collection("users").document(userId).updateData([
            "isActive": true
        ])
    }
    
    // Delete user
    func deleteUser(userId: String) {
        db.collection("users").document(userId).delete()
    }
    
    // Search users
    func searchUsers(by searchText: String) -> [User] {
        if searchText.isEmpty {
            return users
        } else {
            return users.filter {
                $0.fullName.localizedCaseInsensitiveContains(searchText) ||
                $0.email.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    // Get user statistics
    var userStats: (total: Int, active: Int, admins: Int) {
        let total = users.count
        let active = users.filter { $0.isActive }.count
        let admins = users.filter { $0.role == .admin }.count
        return (total, active, admins)
    }
}
