//
//  RootView.swift
//  WorkoutLog
//
//  Created by Alec Hance on 11/6/25.
//

import SwiftUI

struct RootView: View {
    @Environment(FirebaseViewModel.self) var fbVM: FirebaseViewModel
    @Environment(UserViewModel.self) var userVM: UserViewModel

    var body: some View {
        Group {
            if let _ = fbVM.authUserID {
                LogView(userVM: userVM)
                    .task {
                        userVM.lifts = await fbVM.getLifts()
                    }
            } else {
                AuthView()
            }
        }
        .animation(.default, value: fbVM.authUserID)
    }
}

#Preview {
    RootView()
}
