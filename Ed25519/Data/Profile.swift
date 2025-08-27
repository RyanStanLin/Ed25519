import Foundation
import SwiftData

@Model
final class Profile {
    @Attribute(.unique) var name: String
    var publicKey: Data
    var privateKey: Data?

    init(name: String, publicKey: Data, privateKey: Data?) {
        self.name = name
        self.publicKey = publicKey
        self.privateKey = privateKey
    }
    
    var isVerifyOnly: Bool {
        return privateKey == nil || privateKey?.isEmpty == true
    }
}
