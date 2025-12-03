//
//  AdminTabView.swift
//  SportXIOSP
//
//  Created by Jairo Manuel Francisco Gil on 2025-11-09.
//


import SwiftUI

struct AdminTabView: View {
    var body: some View {
        TabView {
            AdminUsersView()
                .tabItem {
                    Image(systemName: "person.3")
                    Text("Users")
                }
            
            AdminItemsView()
                .tabItem {
                    Image(systemName: "cube.box")
                    Text("Items")
                }
            
            AdminOrdersView()
                .tabItem {
                    Image(systemName: "shippingbox")
                    Text("Orders")
                }
            AdminProfileView()
                            .tabItem {
                                Image(systemName: "person.crop.circle")
                                Text("Profile")
                            }
        }
        .accentColor(.blue)
    }
}

#Preview {
    AdminTabView()
}
