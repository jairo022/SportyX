//
//  LoginView.swift
//  SportXIOSP
//
//  Created by Jairo Manuel Francisco Gil on 2025-11-04.
//


import SwiftUI

struct LoginView: View {
    @State private var email = ""
    @State private var password = ""
    
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Header
                VStack(spacing: 10) {
                    Image(systemName: "sportscourt")
                        .font(.system(size: 80))
                        .foregroundColor(.blue)
                    
                    Text("SportX")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("Your Sports Marketplace")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                .padding(.top, 50)
                
                // Form
                VStack(spacing: 15) {
                    TextField("Email", text: $email)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                        .autocorrectionDisabled(true)
                    
                    SecureField("Password", text: $password)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                   
                    if let errorMessage = authViewModel.errorMessage {
                        Text(errorMessage)
                            .foregroundColor(.red)
                            .font(.caption)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    
                    Button("Sign In") {
                        signIn()
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(email.isEmpty || password.isEmpty || authViewModel.isLoading)
                    
                    if authViewModel.isLoading {
                        ProgressView()
                            .padding(.top, 8)
                    }
                }
                .padding(.horizontal)
                
                Spacer()
                
                // Sign Up Link
                NavigationLink {
                    SignUpView()
                } label: {
                    Text("Don't have an account? Sign Up")
                        .foregroundColor(.blue)
                }
                .padding(.bottom, 30)
            }
            .onAppear {
               
                authViewModel.errorMessage = nil
            }
        }
    }
    
    private func signIn() {
        // Clear previous errors
        authViewModel.errorMessage = nil
        authViewModel.signIn(email: email, password: password)
    }
}

#Preview {
    LoginView()
        .environmentObject(AuthViewModel())
}
