import SwiftUI

struct ProfileDetailView: View {
    let profile: Profile
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Profile Name")) {
                    Text(profile.name)
                }

                Section(header: Text("Public Key (Base64)")) {
                    Text(profile.publicKey.base64EncodedString())
                        .lineLimit(nil)
                        .padding([.top, .bottom], 5)
                        .contextMenu {
                            Button(action: {
                                UIPasteboard.general.string = profile.publicKey.base64EncodedString()
                            }) {
                                Text("Copy")
                                Image(systemName: "doc.on.doc")
                            }
                        }
                }

                Section(header: Text("Private Key (Base64)")) {
                    if let privateKey = profile.privateKey {
                        Text(privateKey.base64EncodedString())
                            .lineLimit(nil)
                            .padding([.top, .bottom], 5)
                            .contextMenu {
                                Button(action: {
                                    UIPasteboard.general.string = privateKey.base64EncodedString()
                                }) {
                                    Text("Copy")
                                    Image(systemName: "doc.on.doc")
                                }
                            }
                    } else {
                        Text("Not available (Verify Only Profile)")
                            .foregroundColor(.secondary)
                            .italic()
                    }
                }
            }
            .navigationTitle("Profile Details")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}
