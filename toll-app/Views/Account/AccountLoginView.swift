import SwiftData
import SwiftUI

struct AccountLoginView: View {
    @EnvironmentObject private var authManager: AuthManager
    @ObservedObject private var lang = LanguageManager.shared
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    @State private var showDeleteAlert = false

    var body: some View {
        List {
            if authManager.isSignedIn {
                accountSection
                dangerSection
            } else {
                signInSection
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(lang.t(nb: "Innlogging", en: "Login & Security"))
        .navigationBarTitleDisplayMode(.inline)
        .alert(lang.t(nb: "Slett konto", en: "Delete account"), isPresented: $showDeleteAlert) {
            Button(lang.t(nb: "Slett alt", en: "Delete everything"), role: .destructive) {
                authManager.deleteAccount(modelContext: modelContext)
            }
            Button(lang.t(nb: "Avbryt", en: "Cancel"), role: .cancel) {}
        } message: {
            Text(lang.t(
                nb: "All data slettes fra denne enheten. Dette kan ikke angres.",
                en: "All data will be deleted from this device. This cannot be undone."
            ))
        }
    }

    private var signInSection: some View {
        Section {
            VStack(spacing: 20) {
                Image(systemName: "person.crop.circle.badge.checkmark")
                    .font(.system(size: 52))
                    .foregroundStyle(.blue)
                    .padding(.top, 12)

                VStack(spacing: 6) {
                    Text(lang.t(nb: "Logg inn med Apple ID", en: "Sign in with Apple ID"))
                        .font(.headline)
                    Text(lang.t(
                        nb: "Dataene dine synkroniseres mellom dine enheter.",
                        en: "Your data syncs across all your devices."
                    ))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                }

                Button {
                    authManager.startSignIn()
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "apple.logo")
                            .font(.system(size: 18, weight: .semibold))
                        Text(lang.t(nb: "Fortsett med Apple", en: "Continue with Apple"))
                            .font(.system(size: 17, weight: .semibold))
                    }
                    .foregroundStyle(colorScheme == .dark ? .black : .white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(colorScheme == .dark ? Color.white : Color.black)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .padding(.bottom, 12)
            }
            .frame(maxWidth: .infinity)
        } footer: {
            Text(lang.t(
                nb: "BomKalkulator bruker Sign in with Apple. Vi lagrer ingen personopplysninger på egne servere.",
                en: "BomKalkulator uses Sign in with Apple. We don't store personal data on our own servers."
            ))
        }
    }

    private var accountSection: some View {
        Section {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(Color.blue.gradient)
                        .frame(width: 44, height: 44)
                    Text(initials)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(authManager.displayName.isEmpty
                         ? lang.t(nb: "Apple-bruker", en: "Apple User")
                         : authManager.displayName)
                        .font(.body.weight(.medium))
                    if !authManager.userEmail.isEmpty {
                        Text(authManager.userEmail)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
                Image(systemName: "checkmark.seal.fill")
                    .foregroundStyle(.green)
            }
            .padding(.vertical, 4)

            Button {
                authManager.signOut()
            } label: {
                Label(lang.t(nb: "Logg ut", en: "Sign out"),
                      systemImage: "rectangle.portrait.and.arrow.right")
                    .foregroundStyle(.primary)
            }
        } header: {
            Text("APPLE ID")
        }
    }

    private var dangerSection: some View {
        Section {
            Button(role: .destructive) {
                showDeleteAlert = true
            } label: {
                Label(lang.t(nb: "Slett konto og data", en: "Delete account and data"),
                      systemImage: "trash.fill")
            }
        } header: {
            Text(lang.t(nb: "FARESONE", en: "DANGER ZONE"))
        } footer: {
            Text(lang.t(
                nb: "Sletter all lokal data. For å fjerne Apple-tilgang: Innstillinger > Apple ID > Passord og sikkerhet > Apper som bruker Apple ID.",
                en: "Deletes all local data. To revoke Apple access: Settings > Apple ID > Password & Security > Apps Using Apple ID."
            ))
        }
    }

    private var initials: String {
        let parts = authManager.displayName
            .split(separator: " ")
            .compactMap { $0.first.map { String($0) } }
        if parts.count >= 2 { return (parts[0] + parts[1]).uppercased() }
        return String(authManager.displayName.prefix(2)).uppercased()
    }
}
