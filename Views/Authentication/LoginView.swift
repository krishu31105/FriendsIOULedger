
import SwiftUI

struct LoginView: View {

    @ObservedObject var viewModel: LoginViewModel

    var body: some View {

        ZStack {
            AppTheme.background
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {

                    Spacer(minLength: 30)

                    // App Logo
                    Image("AppLogo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 110, height: 110)

                    Text("Friends IOU Ledger")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(AppTheme.darkBlue)

                    Text("Manage money between friends easily")
                        .foregroundColor(AppTheme.secondaryText)

                    // Face ID Section
                    VStack(spacing: 18) {

                        Image(systemName: "faceid")
                            .font(.system(size: 45))
                            .foregroundColor(AppTheme.orange)

                        Text("Welcome Back!")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)

                        Text("Secure access to your ledger")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.85))

                        Button {
                            Task {
                                await viewModel.authenticateWithFaceID()
                            }
                        } label: {
                            Label(
                                "Login with Face ID",
                                systemImage: "faceid"
                            )
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(AppTheme.orange)
                            .foregroundColor(AppTheme.darkBlue)
                            .cornerRadius(AppTheme.cornerRadius)
                        }
                        .disabled(
                            viewModel.isLoading ||
                            viewModel.showManualLogin
                        )

                        if viewModel.isLoading {
                            ProgressView("Authenticating...")
                                .tint(AppTheme.orange)
                                .foregroundColor(.white)
                        }
                    }
                    .padding(22)
                    .frame(maxWidth: .infinity)
                    .background(AppTheme.darkBlue)
                    .cornerRadius(22)

                    // Manual Login
                    VStack(alignment: .leading, spacing: 16) {

                        Text("Manual Login")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(AppTheme.darkBlue)

                        TextField(
                            "Enter username",
                            text: $viewModel.username
                        )
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .padding()
                        .background(Color.white)
                        .cornerRadius(10)

                        SecureField(
                            "Enter password",
                            text: $viewModel.password
                        )
                        .padding()
                        .background(Color.white)
                        .cornerRadius(10)

                        Button {
                            viewModel.login()
                        } label: {
                            Text("Login")
                                .fontWeight(.bold)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(AppTheme.darkBlue)
                                .foregroundColor(.white)
                                .cornerRadius(AppTheme.cornerRadius)
                        }

                        if !viewModel.errorMessage.isEmpty {
                            Text(viewModel.errorMessage)
                                .font(.footnote)
                                .foregroundColor(AppTheme.danger)
                                .multilineTextAlignment(.center)
                        }
                    }
                    .padding()
                    .background(AppTheme.cardBackground)
                    .cornerRadius(18)

                    Spacer(minLength: 25)
                }
                .padding(22)
            }
        }
    }
}
