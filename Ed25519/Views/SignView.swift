import SwiftUI
import SwiftData

struct SignView: View {
    @Query(sort: \Profile.name) private var allProfiles: [Profile]
    
    private var signableProfiles: [Profile] {
        allProfiles.filter { !$0.isVerifyOnly }
    }
    
    @State private var inputText = ""
    @State private var signedText = ""
    @State private var selectedProfile: Profile?
    @FocusState private var inputIsFocused: Bool
    @State private var isSigning = false

    var body: some View {
        NavigationView {
            Form {
                Section {
                    ZStack(alignment: .topLeading) {
                        if inputText.isEmpty {
                            Text("Enter text")
                                .foregroundStyle(.tertiary)
                                .font(.title2.weight(.bold))
                                .padding(.top, 8)
                                .padding(.leading, 4)
                        }
                        TextEditor(text: $inputText)
                            .frame(height: 150)
                            .font(.title2.weight(.bold))
                            .focused($inputIsFocused)
                    }
                    if !inputText.isEmpty {
                            if signedText.isEmpty {
                                Text("Signature will appear here after signing.")
                                    .foregroundStyle(.secondary)
                                .font(.body.weight(.bold))
                                .padding(.vertical, 4)
                            } else {
                                Text(signedText)
                                    .textSelection(.enabled)
                                    .font(.body.weight(.bold))
                                    .foregroundColor(.accentColor)
                                    .lineLimit(nil)
                                    .padding(.vertical, 4)
                            }
                    }
                }
            }
            .navigationTitle("Sign")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        ForEach(signableProfiles) { profile in
                            Button {
                                selectedProfile = profile
                            } label: {
                                Label(profile.name, systemImage: selectedProfile == profile ? "checkmark" : "")
                            }
                        }
                        if !signableProfiles.isEmpty {
                            Divider()
                        }
                        Button(role: .destructive) {
                            selectedProfile = nil
                        } label: {
                            Label("None", systemImage: selectedProfile == nil ? "checkmark" : "")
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
                    if inputIsFocused {
                        if isSigning {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle())
                                .transition(.move(edge: .trailing).combined(with: .opacity))
                                .animation(.default, value: isSigning)
                        } else {
                            Button {
                                isSigning = true
                                Task {
                                    await signText()
                                    await MainActor.run {
                                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                        isSigning = false
                                    }
                                }
                            } label: {
                                Image(systemName: "checkmark")
                            }
                            .disabled(inputText.isEmpty || selectedProfile == nil)
                            .buttonStyle(.glassProminent)
                            .transition(.move(edge: .trailing).combined(with: .opacity))
                            .animation(.default, value: inputIsFocused)
                        }
                    }
                }
            }
        }
        .onChange(of: selectedProfile) {
            if selectedProfile?.isVerifyOnly == true {
                signedText = ""
            }
        }
    }

    private func signText() async {
        guard let profile = selectedProfile,
              let privateKey = profile.privateKey,
              let messageData = inputText.data(using: .utf8) else { return }

        if let signature = await Task.detached { () -> Data? in
            return CryptoHelper.sign(message: messageData, privateKey: privateKey)
        }.value {
            await MainActor.run {
                signedText = signature.base64EncodedString()
            }
        }
    }
}

#Preview {
    SignView()
        .modelContainer(for: Profile.self, inMemory: true)
}
