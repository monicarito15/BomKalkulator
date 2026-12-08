import SwiftUI

struct AccountProfilView: View {
    @ObservedObject private var lang = LanguageManager.shared
    @AppStorage("driverName") private var driverName: String = ""
    @AppStorage("companyName") private var companyName: String = ""
    @AppStorage("organizationNumber") private var organizationNumber: String = ""
    @AppStorage("accountantEmail") private var accountantEmail: String = ""

    var body: some View {
        List {
            Section {
                LabeledContent(lang.t(nb: "Sjåførnavn", en: "Driver name")) {
                    TextField(lang.t(nb: "Ditt navn", en: "Your name"), text: $driverName)
                        .multilineTextAlignment(.trailing)
                }
                LabeledContent(lang.t(nb: "Selskap", en: "Company")) {
                    TextField(lang.t(nb: "Selskapsnavn", en: "Company name"), text: $companyName)
                        .multilineTextAlignment(.trailing)
                }
                LabeledContent(lang.t(nb: "Organisasjonsnummer", en: "Organization number")) {
                    TextField(lang.t(nb: "Valgfritt", en: "Optional"), text: $organizationNumber)
                        .multilineTextAlignment(.trailing)
                        .keyboardType(.numberPad)
                }
                LabeledContent(lang.t(nb: "Regnskapsfører e-post", en: "Accountant email")) {
                    TextField("email@example.com", text: $accountantEmail)
                        .multilineTextAlignment(.trailing)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                }
            } footer: {
                Text(lang.t(
                    nb: "Brukes i PDF-rapportene dine. Organisasjonsnummeret er valgfritt — legg det til hvis selskapet ditt krever det på kjørerapporter.",
                    en: "Used in your PDF reports. Organization number is optional — add it if your company requires it on trip reports."
                ))
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(lang.t(nb: "Profil", en: "Profile"))
        .navigationBarTitleDisplayMode(.inline)
    }
}
