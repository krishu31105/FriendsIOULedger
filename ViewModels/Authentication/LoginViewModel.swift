
import Foundation
import SwiftUI
import Combine
import LocalAuthentication

@MainActor
class LoginViewModel: ObservableObject {

    // MARK: - Published Properties

    @Published var isAuthenticated = false

    @Published var username = ""
    @Published var password = ""

    @Published var errorMessage = ""

    @Published var isLoading = false

    @Published var failedFaceIDAttempts = 0

    @Published var showManualLogin = false

    // MARK: - Face ID Settings

    private let maximumFaceIDAttempts = 3

    private let authenticationService = AuthenticationService()

    // MARK: - Manual Login

    func login() {

        let enteredUsername = username.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        let enteredPassword = password.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !enteredUsername.isEmpty,
              !enteredPassword.isEmpty else {

            errorMessage = "Please enter username and password."
            return
        }

        if enteredUsername == "admin" &&
            enteredPassword == "123456" {

            isAuthenticated = true
            errorMessage = ""

        } else {

            errorMessage = "Invalid username or password."
        }
    }

    // MARK: - Face ID Authentication

    func authenticateWithFaceID() async {

        guard failedFaceIDAttempts < maximumFaceIDAttempts else {

            showManualLogin = true
            errorMessage = "Maximum Face ID attempts reached. Please login manually."
            return
        }

        isLoading = true
        errorMessage = ""

        defer {
            isLoading = false
        }

        do {

            let success = try await authenticationService.authenticate()

            if success {

                isAuthenticated = true
                failedFaceIDAttempts = 0
                errorMessage = ""

            } else {

                failedFaceIDAttempts += 1

                if failedFaceIDAttempts >= maximumFaceIDAttempts {

                    showManualLogin = true
                    errorMessage = "Maximum Face ID attempts reached. Please login manually."

                } else {

                    errorMessage = "Face ID authentication failed. Please try again."
                }
            }

        } catch {

            failedFaceIDAttempts += 1

            if failedFaceIDAttempts >= maximumFaceIDAttempts {

                showManualLogin = true
                errorMessage = "Face ID unavailable or maximum attempts reached. Please login manually."

            } else {

                errorMessage = error.localizedDescription
            }
        }
    }

    // MARK: - Logout

    func logout() {

        isAuthenticated = false

        username = ""
        password = ""

        errorMessage = ""

        failedFaceIDAttempts = 0
        showManualLogin = false
    }
}
