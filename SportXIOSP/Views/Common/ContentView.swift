//
//  ContentView.swift
//  SportXIOSP
//
//  Created by Jairo Manuel Francisco Gil on 2025-11-03.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        Group {
            if authViewModel.userSession != nil {
                if authViewModel.currentUser?.role == .admin {
                    AdminTabView()
                } else {
                    UserTabView()
                }
            } else {
                LoginView()
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AuthViewModel())
}

#Preview("User Logged In") {
    let authViewModel = AuthViewModel()
   
    return ContentView()
        .environmentObject(authViewModel)
}

#Preview("Admin Logged In") {
    let authViewModel = AuthViewModel()
    
    return ContentView()
        .environmentObject(authViewModel)
}
