enum AuthState: Equatable {
    case loading
    case authenticated(userId: String)
    case unauthenticated
    case error(String)
}
