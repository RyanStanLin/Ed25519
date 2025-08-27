import SwiftUI
import SwiftData

struct AddProfileView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) var dismiss

    @State private var name = ""
    @State private var publicKey = ""
    @State private var privateKey = ""

    @State private var showAlert = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Profile Name")) {
                    TextField("Name", text: $name)
                }

                Section(header: Text("Keys")) {
                    LabeledContent("Public Key") {
                        TextField("Required (Base64)", text: $publicKey)
                    }
                    LabeledContent("Private Key") {
                        TextField("Optional (Base64)", text: $privateKey)
                    }
                    Button("Generate Full Key Pair") {
                        generateKeys()
                    }
                }
            }
            .navigationTitle("New Profile")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        addProfile()
                    }
                    .disabled(name.isEmpty || publicKey.isEmpty)
                }
            }
            .alert(alertTitle, isPresented: $showAlert, actions: {
                Button("OK", role: .cancel) {}
            }, message: {
                Text(alertMessage)
            })
        }
    }

    private func generateKeys() {
        let (pubKeyBytes, privKeyBytes) = CryptoHelper.generateKeyPair()
        self.publicKey = Data(pubKeyBytes).base64EncodedString()
        self.privateKey = Data(privKeyBytes).base64EncodedString()
    }

    private func addProfile() {
        guard let pubKeyData = Data(base64Encoded: publicKey) else {
            alertTitle = "Invalid Public Key"
            alertMessage = "The public key you entered is not a valid Base64 string. Please check and try again."
            showAlert = true
            return
        }

        let privKeyData: Data?
        if privateKey.isEmpty {
            privKeyData = nil
        } else {
            guard let decodedPrivateKey = Data(base64Encoded: privateKey) else {
                alertTitle = "Invalid Private Key"
                alertMessage = "The private key you entered is not a valid Base64 string. Please check and try again."
                showAlert = true
                return
            }
            privKeyData = decodedPrivateKey
        }

        let newProfile = Profile(name: name, publicKey: pubKeyData, privateKey: privKeyData)
        modelContext.insert(newProfile)
        dismiss()
    }
}

#Preview {
    AddProfileView()
        .modelContainer(for: Profile.self, inMemory: true)
}
