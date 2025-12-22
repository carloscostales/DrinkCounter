import SwiftUI

struct AccountView: View {
    @EnvironmentObject private var authStore: AuthStore

    @State private var isLoggingOut = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            List {
                accountSection
                actionsSection
            }
            .navigationTitle("Cuenta")
            .alert("Error", isPresented: .constant(errorMessage != nil)) {
                Button("OK") {
                    errorMessage = nil
                }
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }
}

// MARK: - Sections

private extension AccountView {
    var accountSection: some View {
        Section("Usuario") {
            HStack(spacing: 12) {
                Image(systemName: "person.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.blue)

                VStack(alignment: .leading, spacing: 4) {
                    Text(displayName)
                        .font(.headline)

                    Text(accountDescription)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.vertical, 4)
        }
    }

    var actionsSection: some View {
        Section {
            Button(role: .destructive) {
                logout()
            } label: {
                HStack {
                    if isLoggingOut {
                        ProgressView()
                    } else {
                        Text("Cerrar sesión")
                    }
                }
            }
            .disabled(isLoggingOut)
        }
    }
}

// MARK: - Derived state

private extension AccountView {
    var displayName: String {
        if let email = authStore.email, !email.isEmpty {
            return email
        } else {
            return "Usuario anónimo"
        }
    }

    var accountDescription: String {
        authStore.isAnonymous
        ? "Sesión anónima"
        : "Sesión con email"
    }
}

// MARK: - Actions

private extension AccountView {
    func logout() {
        isLoggingOut = true
        errorMessage = nil

        Task {
            do {
                try await authStore.logout()
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoggingOut = false
        }
    }
}

// MARK: - Preview

#Preview {
    AccountView()
        .environmentObject(AuthStore.shared)
}
