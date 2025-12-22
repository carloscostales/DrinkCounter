import SwiftUI

struct AccountSheetView: View {

    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var auth = AuthStore.shared

    var body: some View {
        VStack(spacing: 20) {

            Text("Cuenta")
                .font(.title2)
                .fontWeight(.bold)

            accountInfo

            Divider()

            Button(role: .destructive) {
                Task {
                    await auth.signOut()
                    dismiss()
                }
            } label: {
                Text("Cerrar sesión")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)

            Spacer()
        }
        .padding()
    }

    // MARK: - Subviews

    @ViewBuilder
    private var accountInfo: some View {
        switch auth.state {
        case .authenticated(let userId):
            VStack(spacing: 4) {
                Text("Usuario autenticado")
                    .font(.headline)

                Text(userId)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .textSelection(.enabled)
            }

        default:
            Text("No autenticado")
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    AccountSheetView()
}
