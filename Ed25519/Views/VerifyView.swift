import SwiftUI
import SwiftData

struct VerifyView: View {
    @Query(sort: \Profile.name) private var profiles: [Profile]
    @State private var inputText = ""
    @State private var signatureText = ""
    @State private var selectedProfile: Profile?
    @FocusState private var inputIsFocused: Bool
    @State private var isVerifying = false
    @State private var showResultAlert = false
    @State private var verificationMessage = ""

    var body: some View {
        NavigationView {
            Form {
                Section {
                    ZStack(alignment: .topLeading) {
                        if inputText.isEmpty {
                            Text("Enter original text")
                                .foregroundStyle(.tertiary)
                                .font(.title2.weight(.bold))
                                .padding(.top, 8)
                                .padding(.leading, 4)
                        }
                        TextEditor(text: $inputText)
                            .frame(height: 120)
                            .font(.title2.weight(.bold))
                            .focused($inputIsFocused)
                    }
                }

                Section (header:Text("Signature")){
                    ZStack(alignment: .topLeading) {
                        if signatureText.isEmpty {
                            Text("Enter signature (Base64)")
                                .foregroundStyle(.tertiary)
                                .font(.body.weight(.bold))
                                .padding(.top, 8)
                                .padding(.leading, 4)
                        }
                        TextEditor(text: $signatureText)
                            .foregroundStyle(.accent)
                            .font(.body.weight(.bold))
                            .textSelection(.enabled)
                    }
                }
            }
            .navigationTitle("Verify")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button {
                            selectedProfile = nil
                        } label: {
                            Label("None", systemImage: selectedProfile == nil ? "checkmark" : "")
                        }
                        if !profiles.isEmpty {
                            Divider()
                        }
                        ForEach(profiles) { profile in
                            Button {
                                selectedProfile = profile
                            } label: {
                                Label(profile.name, systemImage: selectedProfile == profile ? "checkmark" : "")
                            }
                        }
                    } label: {
                        Label {
                            Text(selectedProfile?.name ?? "Select Profile")
                        } icon: {
                            Image(systemName: "person.crop.circle")
                        }
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    if inputIsFocused || !signatureText.isEmpty {
                        if isVerifying {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle())
                                .transition(.move(edge: .trailing).combined(with: .opacity))
                                .animation(.default, value: isVerifying)
                        } else {
                            Button {
                                isVerifying = true
                                Task {
                                    await verifyText()
                                    isVerifying = false
                                    showResultAlert = true
                                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                }
                            } label: {
                                Image(systemName: "checkmark")
                            }
                            .disabled(inputText.isEmpty || signatureText.isEmpty || selectedProfile == nil)
                            .buttonStyle(.glassProminent)
                            .transition(.move(edge: .trailing).combined(with: .opacity))
                            .animation(.default, value: inputIsFocused)
                        }
                    }
                }
            }
            .alert(isPresented: $showResultAlert) {
                Alert(
                    title: Text(verificationMessage.contains("Successfully") ? "Verification Success" : "Verification Failed")
                        .font(.title2.bold()),
                    message: Text(verificationMessage.contains("Successfully")
                                  ? "The signature matches the original text and the selected profile's public key."
                                  : "The signature could not be verified. Please check the original text, signature, and selected profile.")
                        .font(.body),
                    dismissButton: .default(Text("OK"))
                )
            }
        }
    }

    private func verifyText() async {
        guard let profile = selectedProfile,
              let messageData = inputText.data(using: .utf8),
              let signatureData = Data(base64Encoded: signatureText) else {
            verificationMessage = "Verification Failed"
            return
        }

        let result = await Task.detached { () -> Bool in
            return CryptoHelper.verify(signature: signatureData, message: messageData, publicKey: profile.publicKey)
        }.value

        verificationMessage = result ? "Verified Successfully" : "Verification Failed"
    }
}

#Preview {
    VerifyView()
}
