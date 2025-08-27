import Foundation
import ed25519swift

struct CryptoHelper {
    static func generateKeyPair() -> (publicKey: [UInt8], privateKey: [UInt8]) {
        let keyPair = Ed25519.generateKeyPair()
        return (publicKey: keyPair.publicKey, privateKey: keyPair.secretKey)
    }
    
    static func sign(message: Data, privateKey: Data) -> Data? {
        let messageBytes = [UInt8](message)
        let privateKeyBytes = [UInt8](privateKey)
        
        let signatureBytes = Ed25519.sign(message: messageBytes, secretKey: privateKeyBytes)
        
        return Data(signatureBytes)
    }
    
    static func verify(signature: Data, message: Data, publicKey: Data) -> Bool {
        let signatureBytes = [UInt8](signature)
        let messageBytes = [UInt8](message)
        let publicKeyBytes = [UInt8](publicKey)
        
        return Ed25519.verify(signature: signatureBytes, message: messageBytes, publicKey: publicKeyBytes)
    }
}
