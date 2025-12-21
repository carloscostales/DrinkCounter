import SwiftUI

struct LoginView: View {

    @State private var email = ""
    @State private var password = ""

    @ObservedObject private var auth = AuthStore.shared

    var body: some View {
        VStack(spacing: 16) {

            Text("Iniciar sesión")
                .font(.title)

            TextField("Email", text: $email)
                .textInputAutocapitalization(.never)
                .keyboardType(.emailAddress)
                .textFieldStyle(.roundedBorder)

            SecureField("Contraseña", text: $password)
                .textFieldStyle(.roundedBorder)

            if case .error(let message) = auth.state {
                Text(message)
                    .foregroundStyle(.red)
            }

            Button("Entrar") {
                Task {
                    await auth.signIn(
                        email: email,
                        password: password
                    )
                }
            }

            Button("Crear cuenta") {
                Task {
                    await auth.signUp(
                        email: email,
                        password: password
                    )
                }
            }
        }
        .padding()
    }
}

#Preview {
    LoginView()
}
