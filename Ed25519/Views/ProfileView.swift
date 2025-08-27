import SwiftUI
import SwiftData

struct ProfileView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Profile.name) private var profiles: [Profile]

    @State private var showingAddProfile = false
    @State private var profileToView: Profile?
    @State private var isAuthenticatedForDetail = false

    var body: some View {
        NavigationView {
            List {
                ForEach(profiles) { profile in
                    Button(action: {
                        self.profileToView = profile
                        authenticate()
                    }) {
                        HStack {
                            Text(profile.name)
                            Spacer()
                            if profile.isVerifyOnly {
                                Text("Verify Only")
                                    .font(.caption)
                                    .fontWeight(.semibold)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 3)
                                    .background(Color.gray.opacity(0.2))
                                    .cornerRadius(6)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .foregroundColor(.primary)
                    }
                }
                .onDelete(perform: deleteProfiles)
            }
            .navigationTitle("Profiles")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    EditButton()
                }
                ToolbarItem {
                    Button(action: { showingAddProfile.toggle() }) {
                        Label("Add Profile", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddProfile) {
                AddProfileView()
            }
            .sheet(isPresented: $isAuthenticatedForDetail) {
                if let profile = profileToView {
                    ProfileDetailView(profile: profile)
                }
            }
        }
    }
    
    private func authenticate() {
        let authManager = BiometricAuthManager()
        authManager.authenticateUser { success in
            if success {
                self.isAuthenticatedForDetail = true
            } else {
                self.profileToView = nil
            }
        }
    }

    private func deleteProfiles(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(profiles[index])
            }
        }
    }
}
