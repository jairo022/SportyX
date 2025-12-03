//
//  RegisterView.swift
//  SportXIOSP
//
//  Created by Jairo Manuel Francisco Gil on 2025-11-04.
//

//
//  SignUpView.swift
//  SportXIOSP
//

import SwiftUI

struct SignUpView: View {
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var fullName = ""
    
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(spacing: 20) {
            // Header
            VStack(spacing: 10) {
                Image(systemName: "person.crop.circle.badge.plus")
                    .font(.system(size: 60))
                    .foregroundColor(.blue)
                
                Text("Create Account")
                    .font(.title2)
                    .fontWeight(.semibold)
            }
            .padding(.top, 30)
            
            // Form
            VStack(spacing: 15) {
                TextField("Full Name", text: $fullName)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                TextField("Email", text: $email)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
                    .autocorrectionDisabled(true)
                
                SecureField("Password", text: $password)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                SecureField("Confirm Password", text: $confirmPassword)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                
                if let errorMessage = authViewModel.errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .font(.caption)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                
                Button("Sign Up") {
                    signUp()
                }
                .buttonStyle(.borderedProminent)
                .disabled(!isFormValid || authViewModel.isLoading)
                
                if authViewModel.isLoading {
                    ProgressView()
                        .padding(.top, 8)
                }
            }
            .padding(.horizontal)
            
            Spacer()
        }
        .navigationTitle("Sign Up")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
          
            authViewModel.errorMessage = nil
        }
    }
    
    private var isFormValid: Bool {
        !email.isEmpty &&
        !password.isEmpty &&
        !confirmPassword.isEmpty &&
        !fullName.isEmpty &&
        password == confirmPassword
    }
    
    private func signUp() {
        guard password == confirmPassword else {
            authViewModel.errorMessage = "Passwords don't match"
            return
        }
        
        // Clear previous errors
        authViewModel.errorMessage = nil
        authViewModel.signUp(email: email, password: password, fullName: fullName)
    }
}

#Preview {
    NavigationView {
        SignUpView()
            .environmentObject(AuthViewModel())
    }
}
