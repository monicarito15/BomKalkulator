import SwiftUI

struct AccountProfilView: View {
    @ObservedObject private var lang = LanguageManager.shared
    @EnvironmentObject private var authManager: AuthManager
    @AppStorage("driverName") private var driverName: String = ""
    @AppStorage("companyName") private var companyName: String = ""
    @AppStorage("organizationNumber") private var organizationNumber: String = ""
    @AppStorage("reportEmail") private var reportEmail: String = ""

    var body: some View {
        List {
            Section {
                LabeledContent(lang.t(nb: "Sjåførnavn", en: "Driver name")) {
                    if authManager.isSignedIn {
                        Text(authManager.displayName.isEmpty
                             ? lang.t(nb: "Apple-bruker", en: "Apple User")
                             : authManager.displayName)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                    } else {
                        TextField(lang.t(nb: "Ditt navn", en: "Your name"), text: $driverName)
                            .multilineTextAlignment(.trailing)
                    }
                }
                LabeledContent(lang.t(nb: "Selskap", en: "Company")) {
                    TextField(lang.t(nb: "Selskapsnavn", en: "Company name"), text: $companyName)
                        .multilineTextAlignment(.trailing)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(lang.t(nb: "Organisasjonsnummer", en: "Organization number"))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    TextField(lang.t(nb: "Valgfritt", en: "Optional"), text: $organizationNumber)
                        .keyboardType(.numberPad)
                }
                .padding(.vertical, 4)
                if authManager.isSignedIn && !authManager.userEmail.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(lang.t(nb: "Rapport sendes til", en: "Report sent to"))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text(authManager.userEmail)
                            .foregroundStyle(.secondary)
                            .lineLimit(nil)
                    }
                    .padding(.vertical, 4)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(lang.t(nb: "E-post (valgfritt)", en: "Email (optional)"))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    TextField("email@example.com", text: $reportEmail)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                }
                .padding(.vertical, 4)
            } footer: {
                if authManager.isSignedIn {
                    Text(lang.t(
                        nb: "Sjåførnavnet er hentet fra Apple ID og kan ikke endres her. Legg til en ekstra e-post hvis du vil sende rapporten til f.eks. regnskapsfører eller arbeidsgiver.",
                        en: "Driver name is taken from your Apple ID and cannot be changed here. Add an extra email if you want to send the report to e.g. your accountant or employer."
                    ))
                } else {
                    Text(lang.t(
                        nb: "Brukes i PDF-rapportene dine. Legg til en ekstra e-post for å sende rapporten til f.eks. regnskapsfører eller arbeidsgiver.",
                        en: "Used in your PDF reports. Add an extra email to send the report to e.g. your accountant or employer."
                    ))
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(lang.t(nb: "Profil", en: "Profile"))
        .navigationBarTitleDisplayMode(.inline)
    }
}
