//
//  FirebaseViewModel.swift
//  WorkoutLog
//
//  Created by Alec Hance on 8/18/25.
//

import Foundation
import FirebaseFirestore
import FirebaseAuth

@Observable class FirebaseViewModel {
    static let vm = FirebaseViewModel()
    let db: Firestore
    var authUserID: String? = nil
    var isSignedIn: Bool { authUserID != nil }
    
    private init() {
        db = Firestore.firestore()
    }
    
    func register(email: String, password: String) async -> Bool {
        do {
            let result = try await Auth.auth().createUser(withEmail: email, password: password)
            self.authUserID = result.user.uid
            print("Created user:", result.user.uid)
            
            let userData: [String: Any] = [
                "email": email,
                "createdAt": FieldValue.serverTimestamp(),
            ]
            
            
            try await db.collection("USERS").document(result.user.uid).setData(userData)
            
            return true
        } catch {
            print("Registration error:", error.localizedDescription)
            return false
        }
    }

    
    func signIn(email: String, password: String) async -> Bool {
        do {
            let result = try await Auth.auth().signIn(withEmail: email, password: password)
            authUserID = result.user.uid
            return true
        } catch {
            print("Error signing in:", error.localizedDescription)
            return false
        }
    }

    func signOut() {
        do {
            try Auth.auth().signOut()
            authUserID = nil
        } catch {
            print("Error signing out:", error.localizedDescription)
        }
    }

    
    func getLifts() async -> [Lift] {
        guard let uid = authUserID else {
            print("User not signed in")
            return []
        }
        let collectionRef = db.collection("USERS").document(uid).collection("LIFTS")
        
        do {
            let snapshot = try await collectionRef.getDocuments()
            
            let lifts: [Lift] = snapshot.documents.compactMap { doc in
                try? doc.data(as: Lift.self)
            }
            
            return lifts
        } catch {
            print("Error getting lifts: \(error.localizedDescription)")
            return []
        }
    }
    
    func addOrUpdateLift(lift: Lift) async {
        guard let uid = authUserID else {
            print("User not signed in")
            return
        }
        let collectionRef = db.collection("USERS").document(uid).collection("LIFTS")
        
        do {
            try collectionRef.document(lift.id.uuidString).setData(from: lift, merge: true)
            print("Lift added or updated successfully")
        } catch {
            print("Error adding/updating lift: \(error.localizedDescription)")
        }
    }
    
    func removeLift(liftID: String) async {
        guard let uid = authUserID else {
            print("User not signed in")
            return
        }
        do {
            print("liftID: \(liftID)")
            try await db.collection("USERS").document(uid).collection("LIFTS").document(liftID).delete()
        } catch {
            print("Error deleting lift")
        }
    }
}
