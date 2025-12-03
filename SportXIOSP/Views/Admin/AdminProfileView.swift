//
//  AdminProfileView.swift
//  SportXIOSP
//
//  Created by Jairo Manuel Francisco Gil on 2025-11-26.
//

import SwiftUI

struct AdminProfileView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showingLogoutAlert = false
    @State private var showingStats = false
    
    var body: some View {
        NavigationView {
            List {
                // Admin Header Section
                Section {
                    HStack(spacing: 16) {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.blue)
                        
                        VStack(alignment: .leading, spacing: 6) {
                            Text(authViewModel.currentUser?.fullName ?? "Admin User")
                                .font(.title2)
                                .fontWeight(.semibold)
                            
                            Text(authViewModel.currentUser?.email ?? "admin@example.com")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            // Admin Badge
                            HStack {
                                Text("ADMINISTRATOR")
                                    .font(.caption2)
                                    .fontWeight(.bold)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.blue.opacity(0.2))
                                    .foregroundColor(.blue)
                                    .cornerRadius(4)
                                
                                Text("Full Access")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        Spacer()
                    }
                    .padding(.vertical, 8)
                }
                
                // Quick Stats Section
                Section("Quick Stats") {
                    Button {
                        showingStats.toggle()
                    } label: {
                        HStack {
                            Image(systemName: "chart.bar.fill")
                                .foregroundColor(.blue)
                            Text("View Dashboard Analytics")
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    if showingStats {
                        VStack(spacing: 12) {
                            HStack {
                                StatItem(icon: "person.3", value: "1,234", label: "Total Users", color: .green)
                                StatItem(icon: "cube.box", value: "567", label: "Products", color: .blue)
                            }
                            
                            HStack {
                                StatItem(icon: "cart", value: "89", label: "Orders Today", color: .orange)
                                StatItem(icon: "dollarsign.circle", value: "$12,456", label: "Revenue", color: .purple)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                }
                
                // Admin Tools Section
                Section("Admin Tools") {
                    NavigationLink(destination: AdminUsersView()) {
                        Label("User Management", systemImage: "person.3.fill")
                    }
                    
                    NavigationLink(destination: AdminItemsView()) {
                        Label("Product Management", systemImage: "cube.box.fill")
                    }
                    
                    NavigationLink(destination: AdminOrdersView()) {
                        Label("Order Management", systemImage: "shippingbox.fill")
                    }
                    
                    NavigationLink(destination: AnalyticsView()) {
                        Label("Analytics Dashboard", systemImage: "chart.pie.fill")
                    }
                    
                    NavigationLink(destination: SystemSettingsView()) {
                        Label("System Settings", systemImage: "slider.horizontal.3")
                    }
                }
                
                // Account Management Section
                Section("Account") {
                    NavigationLink(destination: AdminEditProfileView()) {
                        Label("Edit Profile", systemImage: "person.crop.circle")
                    }
                    
                    NavigationLink(destination: AdminSecurityView()) {
                        Label("Security Settings", systemImage: "lock.shield")
                    }
                    
                    NavigationLink(destination: AdminNotificationsView()) {
                        Label("Notifications", systemImage: "bell.badge")
                    }
                }
                
                // Support Section
                Section("Support") {
                    NavigationLink(destination: AdminHelpView()) {
                        Label("Admin Help Center", systemImage: "questionmark.circle.fill")
                    }
                    
                    NavigationLink(destination: SystemLogsView()) {
                        Label("System Logs", systemImage: "doc.text.magnifyingglass")
                    }
                }
                
                // Actions Section
                Section {
                    Button(role: .destructive) {
                        showingLogoutAlert = true
                    } label: {
                        HStack {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                            Text("Sign Out")
                            Spacer()
                            Text("Admin")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Admin Profile")
            .alert("Sign Out", isPresented: $showingLogoutAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Sign Out", role: .destructive) {
                    authViewModel.signOut()
                }
            } message: {
                Text("Are you sure you want to sign out of the admin account?")
            }
        }
    }
}

// Stat Item Component
struct StatItem: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
            
            Text(value)
                .font(.headline)
                .fontWeight(.bold)
            
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(8)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(8)
    }
}

// Placeholder views for admin navigation
struct AnalyticsView: View {
    var body: some View {
        Text("Analytics Dashboard")
            .navigationTitle("Analytics")
    }
}

struct SystemSettingsView: View {
    var body: some View {
        Text("System Settings")
            .navigationTitle("System Settings")
    }
}

struct AdminEditProfileView: View {
    var body: some View {
        Text("Admin Edit Profile")
            .navigationTitle("Edit Profile")
    }
}

struct AdminSecurityView: View {
    var body: some View {
        Text("Admin Security Settings")
            .navigationTitle("Security")
    }
}

struct AdminNotificationsView: View {
    var body: some View {
        Text("Admin Notifications")
            .navigationTitle("Notifications")
    }
}

struct AdminHelpView: View {
    var body: some View {
        Text("Admin Help Center")
            .navigationTitle("Admin Help")
    }
}

struct SystemLogsView: View {
    var body: some View {
        Text("System Logs")
            .navigationTitle("System Logs")
    }
}

#Preview {
    AdminProfileView()
        .environmentObject(AuthViewModel())
}

#Preview("With Admin Data") {
    let authViewModel = AuthViewModel()
    authViewModel.currentUser = User(
        id: "admin123",
        email: "admin@sportx.com",
        fullName: "System Administrator",
        role: .admin,
        cart: [],
        createdAt: Date(),
        isActive: true
    )
    
    return AdminProfileView()
        .environmentObject(authViewModel)
}
