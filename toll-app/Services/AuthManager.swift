import AuthenticationServices
import SwiftData
import SwiftUI

@MainActor
final class AuthManager: NSObject, ObservableObject {

    @Published var isSignedIn: Bool = false
    @Published var displayName: String = ""
    @Published var userEmail: String = ""

    private var authorizationController: ASAuthorizationController?

    private static let identifierKey = "appleUserIdentifier"
    private static let nameKey       = "appleDisplayName"
    private static let emailKey      = "appleUserEmail"

    override init() {
        super.init()
        guard let identifier = KeychainHelper.read(forKey: Self.identifierKey) else { return }
        displayName = UserDefaults.standard.string(forKey: Self.nameKey) ?? ""
        userEmail   = UserDefaults.standard.string(forKey: Self.emailKey) ?? ""
        isSignedIn  = true
        Task { await verifyCredential(identifier) }
    }

    // Programmatic sign-in: creates ASAuthorizationController with self as delegate.
    // This avoids the presentation context issue of SignInWithAppleButton inside overlays.
    func startSignIn() {
        let request = ASAuthorizationAppleIDProvider().createRequest()
        request.requestedScopes = [.fullName, .email]
        let controller = ASAuthorizationController(authorizationRequests: [request])
        controller.delegate = self
        controller.presentationContextProvider = self
        authorizationController = controller  // retain until authorization completes
        controller.performRequests()
    }

    func signOut() {
        KeychainHelper.delete(forKey: Self.identifierKey)
        isSignedIn  = false
        displayName = ""
        userEmail   = ""
    }

    func deleteAccount(modelContext: ModelContext) {
        try? modelContext.delete(model: WorkTrip.self)
        try? modelContext.delete(model: UserVehicle.self)
        try? modelContext.save()
        ["driverName", "companyName", "organizationNumber", "reportEmail",
         Self.nameKey, Self.emailKey, "activeWorkTrip"]
            .forEach { UserDefaults.standard.removeObject(forKey: $0) }
        signOut()
    }

    private func handleAuthorization(_ credential: ASAuthorizationAppleIDCredential) {
        KeychainHelper.save(credential.user, forKey: Self.identifierKey)

        if let components = credential.fullName {
            let name = PersonNameComponentsFormatter().string(from: components)
            if !name.isEmpty {
                UserDefaults.standard.set(name, forKey: Self.nameKey)
                displayName = name
                if (UserDefaults.standard.string(forKey: "driverName") ?? "").isEmpty {
                    UserDefaults.standard.set(name, forKey: "driverName")
                }
            }
        } else {
            displayName = UserDefaults.standard.string(forKey: Self.nameKey) ?? ""
        }

        if let email = credential.email {
            UserDefaults.standard.set(email, forKey: Self.emailKey)
            userEmail = email
        } else {
            userEmail = UserDefaults.standard.string(forKey: Self.emailKey) ?? ""
        }

        isSignedIn = true
    }

    private func verifyCredential(_ userIdentifier: String) async {
        let provider = ASAuthorizationAppleIDProvider()
        guard let state = try? await provider.credentialState(forUserID: userIdentifier) else { return }
        if state == .revoked || state == .notFound { signOut() }
    }
}

extension AuthManager: ASAuthorizationControllerDelegate {
    nonisolated func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithAuthorization authorization: ASAuthorization
    ) {
        guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential else { return }
        Task { @MainActor in
            self.handleAuthorization(credential)
            self.authorizationController = nil
        }
    }

    nonisolated func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithError error: Error
    ) {
        Task { @MainActor in self.authorizationController = nil }
        #if DEBUG
        if (error as? ASAuthorizationError)?.code != .canceled {
            print("Sign in with Apple error: \(error)")
        }
        #endif
    }
}

extension AuthManager: ASAuthorizationControllerPresentationContextProviding {
    // Returns the key window so Apple can present the sign-in sheet over it.
    nonisolated func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow } ?? UIWindow()
    }
}
