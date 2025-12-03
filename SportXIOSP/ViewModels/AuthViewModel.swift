//
//  AuthViewModel.swift
//  SportXIOSP
//
//  Created by Jairo Manuel Francisco Gil on 2025-11-04.
//


import Foundation
import Combine
import FirebaseAuth
import FirebaseFirestore

class AuthViewModel: ObservableObject {
    @Published var userSession: FirebaseAuth.User?
    @Published var currentUser: User?
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
    
    private let db = Firestore.firestore()
    
    init() {
        self.userSession = Auth.auth().currentUser
        fetchUser()
    }
    
    func signIn(email: String, password: String) {
        isLoading = true
        errorMessage = nil
        
        Auth.auth().signIn(withEmail: email, password: password) { [weak self] result, error in
            guard let self = self else { return }
            self.isLoading = false
            
            if let error = error {
                self.errorMessage = self.getSignInErrorMessage(error)
                print("Sign in error: \(error.localizedDescription)")
                return
            }
            
            self.userSession = result?.user
            self.fetchUser()
        }
    }
    
    func signUp(email: String, password: String, fullName: String) {
        isLoading = true
        errorMessage = nil
        
        Auth.auth().createUser(withEmail: email, password: password) { [weak self] result, error in
            guard let self = self else { return }
            self.isLoading = false
            
            if let error = error {
                self.errorMessage = self.getSignUpErrorMessage(error)
                print("Sign up error: \(error.localizedDescription)")
                return
            }
            
            guard let user = result?.user else { return }
            self.userSession = user
            
            let newUser = User(
                id: user.uid,
                email: email,
                fullName: fullName,
                role: .user,
                cart: [],
                createdAt: Date(),
                isActive: true
            )
            
            self.saveUserToFirestore(user: newUser)
        }
    }
    
    private func getSignInErrorMessage(_ error: Error) -> String {
        let nsError = error as NSError
        if let errorCode = AuthErrorCode(rawValue: nsError.code) {
            switch errorCode {
            case .invalidEmail:
                return "Please enter a valid email address."
            case .wrongPassword:
                return "Incorrect password. Please try again."
            case .userNotFound:
                return "No account found with this email. Please sign up first."
            case .userDisabled:
                return "This account has been disabled. Please contact support."
            case .networkError:
                return "Network error. Please check your internet connection."
            default:
                return "Sign in failed. Please try again."
            }
        }
        return "Sign in failed. Please try again."
    }
    
    private func getSignUpErrorMessage(_ error: Error) -> String {
        let nsError = error as NSError
        if let errorCode = AuthErrorCode(rawValue: nsError.code) {
            switch errorCode {
            case .invalidEmail:
                return "Please enter a valid email address."
            case .emailAlreadyInUse:
                return "An account with this email already exists. Please sign in instead."
            case .weakPassword:
                return "Password is too weak. Please choose a stronger password."
            case .networkError:
                return "Network error. Please check your internet connection."
            default:
                return "Sign up failed. Please try again."
            }
        }
        return "Sign up failed. Please try again."
    }
    
    private func saveUserToFirestore(user: User) {
        do {
            try db.collection("users").document(user.id).setData(from: user)
            self.currentUser = user
        } catch {
            self.errorMessage = "Error saving user data. Please try again."
            print("Error saving user: \(error)")
        }
    }
    
    func fetchUser() {
        guard let uid = userSession?.uid else { return }
        
        db.collection("users").document(uid).getDocument { snapshot, error in
            if let error = error {
                print("Error fetching user: \(error)")
                return
            }
            
            guard let user = try? snapshot?.data(as: User.self) else { return }
            self.currentUser = user
        }
    }
    
    func createAdminUser(email: String, password: String, fullName: String) {
        Auth.auth().createUser(withEmail: email, password: password) { result, error in
            if let error = error {
                print("Admin creation error: \(error.localizedDescription)")
                return
            }
            
            guard let user = result?.user else { return }
            self.userSession = user
            
            let adminUser = User(
                id: user.uid,
                email: email,
                fullName: fullName,
                role: .admin,
                cart: [],
                createdAt: Date(),
                isActive: true
            )
            
            self.saveUserToFirestore(user: adminUser)
        }
    }
    
    func createTestAdmin() {
        createAdminUser(email: "admin@sportx.com", password: "admin123", fullName: "Admin User")
    }
    
    func signOut() {
        do {
            try Auth.auth().signOut()
            self.userSession = nil
            self.currentUser = nil
            self.errorMessage = nil
        } catch {
            print("Sign out error: \(error)")
        }
    }
}
