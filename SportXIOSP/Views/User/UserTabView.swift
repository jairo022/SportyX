//
//  UserTabView.swift
//  SportXIOSP
//
//  Created by Jairo Manuel Francisco Gil on 2025-11-04.
//

import SwiftUI

struct UserTabView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        TabView {
            MarketplaceView()
                .tabItem {
                    Image(systemName: "house")
                    Text("Marketplace")
                }
            
            CartView()
                .tabItem {
                    Image(systemName: "cart")
                    Text("Cart")
                }
            
            OrdersView()
                .tabItem {
                    Image(systemName: "list.bullet")
                    Text("Orders")
                }
            
            ProfileView()
                .tabItem {
                    Image(systemName: "person")
                    Text("Profile")
                }
            
        }
    }
}

#Preview {
    UserTabView()
        .environmentObject(AuthViewModel())
}
